import UIKit
import PhotosUI

class HomeCollectionViewController: UICollectionViewController, UINavigationControllerDelegate {

    let sectionTitles = ["Outfit", "Upper", "Bottoms", "Dresses", "Shoes", "Accessories"]

    var showOnlyFavorites = false
    var activeFilter = WardrobeFilter()
    var isSearching = false
    var searchText = ""
    private var pendingDetailPresentation: DispatchWorkItem?
    private var pendingSearchReload: DispatchWorkItem?

    func filterItems(with text: String) {
        searchText = text
        isSearching = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let cursorOffset = currentSearchCursorOffset()
        pendingSearchReload?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }

            UIView.performWithoutAnimation {
                self.collectionView.reloadSections(IndexSet(integersIn: 1..<(self.sectionTitles.count + 1)))
                self.collectionView.layoutIfNeeded()
            }

            DispatchQueue.main.async { [weak self] in
                self?.restoreSearchFocus(cursorOffset: cursorOffset)
            }
        }

        pendingSearchReload = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08, execute: workItem)
    }

    func filteredItems(for category: CategoryType) -> [ClothingItem] {
        var items = WardrobeStore.shared.items(for: category)

        if showOnlyFavorites {
            items = items.filter { $0.isFavourite }
        }

        if !searchText.isEmpty {
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            items = items.filter {
                $0.name.lowercased().contains(query) ||
                $0.subCategory.lowercased().contains(query) ||
                $0.occasion.lowercased().contains(query) ||
                $0.brand.lowercased().contains(query)
            }
        }

        if !activeFilter.availability.isEmpty {
            items = items.filter { $0.status == activeFilter.availability }
        }

        if !activeFilter.colors.isEmpty {
            items = items.filter { activeFilter.colors.contains($0.color.lowercased()) }
        }

        if !activeFilter.fabrics.isEmpty {
            items = items.filter { activeFilter.fabrics.contains($0.fabric) }
        }

        if !activeFilter.occasions.isEmpty {
            items = items.filter { activeFilter.occasions.contains($0.occasion) }
        }

        if !activeFilter.seasons.isEmpty {
            items = items.filter { activeFilter.seasons.contains(displaySeason(for: $0.season)) }
        }

        if !activeFilter.brands.isEmpty {
            items = items.filter { activeFilter.brands.contains($0.brand) }
        }

        return items
    }

    func openFilterScreen() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let filterVC = storyboard.instantiateViewController(withIdentifier: "FilterViewController") as! FilterViewController
        filterVC.currentFilter = activeFilter
        filterVC.onApply = { [weak self] filter in
            self?.activeFilter = filter
            self?.collectionView.reloadData()
        }
        let nav = UINavigationController(rootViewController: filterVC)
        present(nav, animated: true)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark

        applyTheme()
        title = nil

        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: NSNotification.Name("ItemDeleted"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: NSNotification.Name("ItemAdded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: NSNotification.Name("FavouriteUpdated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: NSNotification.Name("ItemStatusUpdated"), object: nil)

        setupCollectionView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        applyTheme()
        WardrobeStore.shared.loadFromDisk()
        collectionView.reloadData()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    @objc func reloadData() {
        WardrobeStore.shared.loadFromDisk()
        collectionView.reloadData()
    }

    func setupCollectionView() {
        collectionView.collectionViewLayout = createLayout()
        collectionView.backgroundColor = .clear
        installThemeBackground()
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 28, right: 0)

        collectionView.register(UINib(nibName: "SearchCell", bundle: nil),
                                forCellWithReuseIdentifier: "SearchCell")
        collectionView.register(UINib(nibName: "OutfitItemCell", bundle: nil),
                                forCellWithReuseIdentifier: "OutfitItemCell")
        collectionView.register(UINib(nibName: "SectionHeaderView", bundle: nil),
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                withReuseIdentifier: "headerView")
    }

    private func refocusSearchBar() {
        let indexPath = IndexPath(item: 0, section: 0)
        guard let cell = collectionView.cellForItem(at: indexPath) as? SearchCell else { return }
        cell.focusSearchBar()
    }

    private func currentSearchCursorOffset() -> Int? {
        let indexPath = IndexPath(item: 0, section: 0)
        guard let cell = collectionView.cellForItem(at: indexPath) as? SearchCell else { return nil }
        return cell.cursorOffset()
    }

    private func restoreSearchFocus(cursorOffset: Int?) {
        let indexPath = IndexPath(item: 0, section: 0)
        guard let cell = collectionView.cellForItem(at: indexPath) as? SearchCell else { return }
        cell.focusSearchBar(cursorOffset: cursorOffset)
    }

    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        1 + sectionTitles.count
    }

    override func collectionView(_ collectionView: UICollectionView,
                                 numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }

        let categoryIndex = section - 1
        return filteredItems(for: category(for: categoryIndex)).count
    }

    override func collectionView(_ collectionView: UICollectionView,
                                 cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SearchCell", for: indexPath) as! SearchCell
            cell.homeVC = self
            cell.configure(with: searchText)
            return cell
        }

        let categoryIndex = indexPath.section - 1
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OutfitItemCell", for: indexPath) as! OutfitItemCell
            let item = filteredItems(for: category(for: categoryIndex))[indexPath.item]
            let style: OutfitItemCell.DisplayStyle = categoryIndex == 0 ? .featured : .compact
        cell.configure(with: item, style: style, showHeart: false, suppressCardGlow: true)
        cell.onDoubleTapFavourite = { [weak self] in
            self?.pendingDetailPresentation?.cancel()
            self?.pendingDetailPresentation = nil
        }
        return cell
    }

    override func collectionView(_ collectionView: UICollectionView,
                                 viewForSupplementaryElementOfKind kind: String,
                                 at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: "headerView",
            for: indexPath
        ) as! SectionHeaderView

        if indexPath.section == 0 {
            header.configure(withTitle: "", showsChevron: false)
            header.onChevronTapped = nil
            return header
        }

        let categoryIndex = indexPath.section - 1
        let items = filteredItems(for: category(for: categoryIndex))
        header.configure(withTitle: items.isEmpty ? "" : sectionTitles[categoryIndex], showsChevron: true)
        header.onChevronTapped = { [weak self] in
            guard let self, !items.isEmpty else { return }
            self.openCategoryScreen(for: categoryIndex)
        }

        return header
    }

    func createLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { [weak self] sectionIndex, _ in
            guard let self else { return nil }

            if sectionIndex == 0 {
                return self.searchLayout()
            }

            let categoryIndex = sectionIndex - 1
            let section = categoryIndex == 0 ? self.featuredLeadingLayout() : self.smallHorizontalLayout()
            section.boundarySupplementaryItems = [self.headerItem()]
            return section
        }
    }

    private func headerItem() -> NSCollectionLayoutBoundarySupplementaryItem {
        NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(52)),
            elementKind: UICollectionView.elementKindSectionHeader,
            alignment: .top
        )
    }

    func featuredLeadingLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
        )
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .absolute(246), heightDimension: .absolute(300)),
            subitems: [item]
        )
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
        section.interGroupSpacing = 14
        section.contentInsets = .init(top: 8, leading: 14, bottom: 22, trailing: 14)
        return section
    }

    func searchLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
        )
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .absolute(166)),
            subitems: [item]
        )
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = .init(top: 0, leading: 14, bottom: 0, trailing: 14)
        return section
    }

    private func displaySeason(for season: Season) -> String {
        switch season {
        case .winter:
            return "Winter"
        case .summer:
            return "Summer"
        case .allSeason, .spring, .autumn:
            return "All Season"
        }
    }

    func smallHorizontalLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
        )
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .absolute(132), heightDimension: .absolute(196)),
            subitems: [item]
        )
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
        section.interGroupSpacing = 10
        section.contentInsets = .init(top: 8, leading: 14, bottom: 22, trailing: 14)
        return section
    }

    private func category(for index: Int) -> CategoryType {
        switch index {
        case 0: return .outfit
        case 1: return .upper
        case 2: return .bottoms
        case 3: return .dresses
        case 4: return .shoes
        default: return .accessories
        }
    }

    func showAddItemOptions() {
        let alert = UIAlertController(title: "Add Item", message: nil, preferredStyle: .actionSheet)

        alert.addAction(UIAlertAction(title: "Take Photo", style: .default) { [weak self] _ in
            self?.openCamera()
        })

        alert.addAction(UIAlertAction(title: "Choose from Gallery", style: .default) { [weak self] _ in
            self?.openGallery()
        })

        alert.addAction(UIAlertAction(title: "Browse Internet", style: .default) { [weak self] _ in
            self?.openInternet()
        })

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    func openStatsScreen() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "StatsViewController")
        navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction func plusTapped(_ sender: UIBarButtonItem) {
        showAddItemOptions()
    }

    @IBAction func heartTapped(_ sender: UIButton) {
        showOnlyFavorites.toggle()
        collectionView.reloadData()
    }

    func openCamera() {
        let vc = storyboard!.instantiateViewController(withIdentifier: "CameraViewController") as! CameraViewController
        vc.onImageCaptured = { [weak self] image in
            DispatchQueue.main.async {
                self?.presentAddDetails(with: image)
            }
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    func openGallery() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    func openInternet() {
        print("Internet tapped")
    }

    private func presentAddDetails(with image: UIImage) {
        let vc = storyboard!.instantiateViewController(withIdentifier: "AddDetailsCollectionViewController") as! AddDetailsCollectionViewController
        vc.selectedImage = image
        navigationController?.pushViewController(vc, animated: true)
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.section > 0 else { return }

        let index = indexPath.section - 1
        let item = filteredItems(for: category(for: index))[indexPath.item]
        pendingDetailPresentation?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            let vc = self.storyboard!.instantiateViewController(withIdentifier: "ItemDetailSheetVC") as! ItemDetailSheetVC
            vc.item = item
            vc.modalPresentationStyle = .pageSheet

            if let sheet = vc.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }

            self.present(vc, animated: true)
        }
        pendingDetailPresentation = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22, execute: workItem)
    }

    private func openCategoryScreen(for categoryIndex: Int) {
        let vc = WardrobeCategoryViewController(category: category(for: categoryIndex), title: sectionTitles[categoryIndex])
        navigationController?.pushViewController(vc, animated: true)
    }

    private func applyTheme() {
        let color = WardrobeTheme.background(traitCollection)
        view.backgroundColor = color
        collectionView?.backgroundColor = .clear
        installThemeBackground()
        applyTabBarTheme()
    }

    private func installThemeBackground() {
        guard collectionView != nil else { return }

        let container = UIView(frame: collectionView.bounds)
        container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        applyWardrobeScreenBackground(to: container)

        collectionView.backgroundView = container
    }

    private func applyTabBarTheme() {
        guard let tabBar = tabBarController?.tabBar else { return }
        tabBar.isTranslucent = true
        tabBar.tintColor = WardrobeTheme.accent(traitCollection)
        tabBar.unselectedItemTintColor = WardrobeTheme.title(traitCollection).withAlphaComponent(0.72)
        tabBar.backgroundColor = .clear
        tabBar.barTintColor = .clear

        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
}

extension HomeCollectionViewController: PHPickerViewControllerDelegate {

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let result = results.first else { return }

        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
            guard let self, let image = object as? UIImage else {
                print("❌ Failed to load home gallery image:", error?.localizedDescription ?? "unknown")
                return
            }

            DispatchQueue.main.async {
                self.presentAddDetails(with: image)
            }
        }
    }
}

final class WardrobeCategoryViewController: UICollectionViewController {

    private let wardrobeCategory: CategoryType
    private let screenTitle: String
    private var groupedItems: [(name: String, items: [ClothingItem])] = []

    init(category: CategoryType, title: String) {
        self.wardrobeCategory = category
        self.screenTitle = title
        super.init(collectionViewLayout: UICollectionViewLayout())
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        applyTheme()
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 28, right: 0)
        collectionView.register(UINib(nibName: "OutfitItemCell", bundle: nil), forCellWithReuseIdentifier: "OutfitItemCell")
        collectionView.register(UINib(nibName: "SectionHeaderView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "headerView")
        collectionView.collectionViewLayout = createLayout()
        configureNavigationTitle()
        configureBackButton()
        reloadGroups()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        applyTheme()
        reloadGroups()
        collectionView.reloadData()
    }

    private func reloadGroups() {
        let items = WardrobeStore.shared.items(for: wardrobeCategory)
        groupedItems = Dictionary(grouping: items) { item in
            let trimmed = item.subCategory.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? screenTitle : trimmed
        }
        .map { key, value in
            (name: key, items: value.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending })
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func configureNavigationTitle() {
        let titleLabel = UILabel()
        titleLabel.text = screenTitle
        titleLabel.textColor = WardrobeTheme.title(traitCollection)
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        navigationItem.titleView = titleLabel
    }

    private func configureBackButton() {
        let backButton = UIButton(type: .system)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = WardrobeTheme.title(traitCollection).withAlphaComponent(0.86)
        backButton.backgroundColor = WardrobeTheme.controlFill(traitCollection)
        backButton.layer.cornerRadius = 19
        backButton.layer.borderWidth = 0
        backButton.layer.shadowColor = WardrobeTheme.shadow(traitCollection).cgColor
        backButton.layer.shadowOpacity = 0.26
        backButton.layer.shadowRadius = 12
        backButton.layer.shadowOffset = CGSize(width: 0, height: 6)
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        NSLayoutConstraint.activate([
            backButton.widthAnchor.constraint(equalToConstant: 38),
            backButton.heightAnchor.constraint(equalToConstant: 38)
        ])

        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: backButton)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        groupedItems.count
    }

    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        groupedItems[section].items.count
    }

    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "OutfitItemCell", for: indexPath) as! OutfitItemCell
        let item = groupedItems[indexPath.section].items[indexPath.item]
        cell.configure(with: item, style: .compact, showHeart: false)
        return cell
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ItemDetailSheetVC") as! ItemDetailSheetVC
        vc.item = groupedItems[indexPath.section].items[indexPath.item]
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }

    override func collectionView(_ collectionView: UICollectionView,
                                 viewForSupplementaryElementOfKind kind: String,
                                 at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "headerView", for: indexPath) as! SectionHeaderView
        header.configure(withTitle: groupedItems[indexPath.section].name, showsChevron: false)
        header.onChevronTapped = nil
        return header
    }

    private func createLayout() -> UICollectionViewLayout {
        let configuration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.interSectionSpacing = 24

        return UICollectionViewCompositionalLayout(sectionProvider: { _, _ in
            let item = NSCollectionLayoutItem(
                layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1))
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: .init(widthDimension: .absolute(132), heightDimension: .absolute(196)),
                subitems: [item]
            )
            let section = NSCollectionLayoutSection(group: group)
            section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
            section.interGroupSpacing = 10
            section.contentInsets = .init(top: 8, leading: 14, bottom: 4, trailing: 14)
            section.boundarySupplementaryItems = [self.headerItem()]
            return section
        }, configuration: configuration)
    }

    private func headerItem() -> NSCollectionLayoutBoundarySupplementaryItem {
        NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(40)),
            elementKind: UICollectionView.elementKindSectionHeader,
            alignment: .top
        )
    }

    private func applyTheme() {
        let color = WardrobeTheme.background(traitCollection)
        view.backgroundColor = color
        collectionView?.backgroundColor = .clear
        if let collectionView {
            let container = UIView(frame: collectionView.bounds)
            container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            applyWardrobeScreenBackground(to: container)
            collectionView.backgroundView = container
        }
        if let tabBar = tabBarController?.tabBar {
            tabBar.isTranslucent = true
            tabBar.tintColor = WardrobeTheme.accent(traitCollection)
            tabBar.unselectedItemTintColor = WardrobeTheme.title(traitCollection).withAlphaComponent(0.72)
            tabBar.backgroundColor = .clear
            tabBar.barTintColor = .clear

            let appearance = UITabBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.backgroundColor = .clear
            appearance.shadowColor = .clear
            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        }
    }
}
