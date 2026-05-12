import UIKit

// MARK: - Filter State

struct WardrobeFilter {
    var availability: String = ""
    var colors: [String] = []
    var fabrics: [String] = []
    var occasions: [String] = []
    var seasons: [String] = []
    var brands: [String] = []
 
    var isEmpty: Bool {
        return availability.isEmpty && colors.isEmpty && fabrics.isEmpty
            && occasions.isEmpty && seasons.isEmpty && brands.isEmpty
    }
}
 
typealias FilterApplyCallback = (WardrobeFilter) -> Void

// MARK: - ViewController

class FilterViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {
    
    // ✅ IMPORTANT
    @IBOutlet weak var collectionView: UICollectionView!
    
    var onApply: FilterApplyCallback?
          var currentFilter = WardrobeFilter()
          private var workingFilter = WardrobeFilter()
       
          private enum FilterSection: Int, CaseIterable {
              case availability = 0
              case colours
              case fabrics
              case occasions
              case season
              case brand
          }
       
          private let sectionTitles = [
              "AVAILABILITY", "COLOURS", "FABRICS", "OCCASIONS", "SEASON", "BRAND"
          ]
       
          private let availabilityOptions = ["Available", "In Laundry", "Needs Repair", "Lent Out", "Borrowed"]
       
          // ✅ FIX 5: All options computed dynamically from WardrobeStore
          // Falls back to defaults if store is empty
          private var colorOptions: [String] {
              let stored = Array(Set(WardrobeStore.shared.wardrobeItems.map { $0.color.lowercased() })).sorted()
              return stored.isEmpty
                  ? ["black","white","blue","red","gray","beige","brown","green","pink","purple"]
                  : stored
          }
          private var fabricOptions: [String] {
              let defaults = ["Cotton","Denim","Silk","Wool","Linen","Polyester","Leather","Cashmere"]
              let stored = Array(Set(WardrobeStore.shared.wardrobeItems.map { $0.fabric })).sorted()
              return Array(Set(defaults + stored)).sorted()
          }
          private var occasionOptions: [String] {
              let defaults = ["Casual","Work","Party","Formal","Sport","Beach"]
              let stored = Array(Set(WardrobeStore.shared.wardrobeItems.map { $0.occasion })).sorted()
              return Array(Set(defaults + stored)).sorted()
          }
          private var brandOptions: [String] {
              let defaults = ["Zara","H&M","Nike","Adidas","Gucci","Prada","Uniqlo","Gap"]
              let stored = Array(Set(WardrobeStore.shared.wardrobeItems.map { $0.brand })).sorted()
              return Array(Set(defaults + stored)).sorted()
          }
          private let seasonOptions = ["Winter","Summer","All Season"]
       
          // MARK: - Lifecycle
       
          override func viewDidLoad() {
              super.viewDidLoad()
              overrideUserInterfaceStyle = .dark
              workingFilter = currentFilter
              applyTheme()
       
              // Kill storyboard FlowLayout
              collectionView.collectionViewLayout = UICollectionViewFlowLayout()
              collectionView.delegate   = self
              collectionView.dataSource = self
              setupCollectionView()
       
              DispatchQueue.main.async {
                  self.collectionView.setCollectionViewLayout(self.createLayout(), animated: false)
              }
          }
       
          override func viewWillAppear(_ animated: Bool) {
              super.viewWillAppear(animated)
              navigationController?.setNavigationBarHidden(true, animated: false)
              applyTheme()
              collectionView.reloadData()
          }

          override func viewDidLayoutSubviews() {
              super.viewDidLayoutSubviews()
              collectionView.collectionViewLayout.invalidateLayout()
          }
       
          // MARK: - IBActions
       
          // ✅ FIX 4: Clear All resets workingFilter and reloads
          @IBAction func clearAllTapped(_ sender: Any) {
              workingFilter = WardrobeFilter()
              collectionView.reloadData()
          }
       
          @IBAction func applyTapped(_ sender: Any) {
              onApply?(workingFilter)
              dismiss(animated: true)
          }
       
          // MARK: - Setup
       
          private func setupCollectionView() {
              collectionView.backgroundColor = WardrobeTheme.background(traitCollection)
              collectionView.alwaysBounceVertical = true
              collectionView.contentInsetAdjustmentBehavior = .always
              collectionView.contentInset = UIEdgeInsets(top: 24, left: 0, bottom: 40, right: 0)
       
              collectionView.register(UINib(nibName: "CategoryChipCell", bundle: nil),
                                      forCellWithReuseIdentifier: "CategoryChipCell")
              collectionView.register(UINib(nibName: "ColorSectionCell", bundle: nil),
                                      forCellWithReuseIdentifier: "ColorSectionCell")
              collectionView.register(FilterSectionHeaderView.self,
                                      forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                      withReuseIdentifier: "FilterSectionHeader")
          }
       
          // MARK: - DataSource
       
          func numberOfSections(in collectionView: UICollectionView) -> Int {
              FilterSection.allCases.count
          }
       
          func collectionView(_ collectionView: UICollectionView,
                              numberOfItemsInSection section: Int) -> Int {
              guard let sec = FilterSection(rawValue: section) else { return 0 }
              switch sec {
              case .colours:      return 1
              case .availability: return availabilityOptions.count
              case .fabrics:      return fabricOptions.count
              case .occasions:    return occasionOptions.count
              case .season:       return seasonOptions.count
              case .brand:        return brandOptions.count
              }
          }
       
          func collectionView(_ collectionView: UICollectionView,
                              cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
              guard let sec = FilterSection(rawValue: indexPath.section) else { fatalError() }
       
              if sec == .colours {
                  let cell = collectionView.dequeueReusableCell(
                      withReuseIdentifier: "ColorSectionCell", for: indexPath) as! ColorSectionCell
                  cell.selectedColors = workingFilter.colors
                  cell.configure(colors: colorOptions, showAddButton: false)
                  cell.onColorSelected = { [weak self] colors in self?.workingFilter.colors = colors }
                  return cell
              }
       
              let cell = collectionView.dequeueReusableCell(
                  withReuseIdentifier: "CategoryChipCell", for: indexPath) as! CategoryChipCell
              cell.showsGlassEffect = false
       
              let text: String; let isSelected: Bool
              switch sec {
              case .availability:
                  text = availabilityOptions[indexPath.item]
                  isSelected = workingFilter.availability == text
              case .fabrics:
                  text = fabricOptions[indexPath.item]
                  isSelected = workingFilter.fabrics.contains(text)
              case .occasions:
                  text = occasionOptions[indexPath.item]
                  isSelected = workingFilter.occasions.contains(text)
              case .season:
                  text = seasonOptions[indexPath.item]
                  isSelected = workingFilter.seasons.contains(text)
              case .brand:
                  text = brandOptions[indexPath.item]
                  isSelected = workingFilter.brands.contains(text)
              default:
                  text = ""; isSelected = false
              }
              cell.configure(text: text, selected: isSelected)
              return cell
          }
       
          func collectionView(_ collectionView: UICollectionView,
                              viewForSupplementaryElementOfKind kind: String,
                              at indexPath: IndexPath) -> UICollectionReusableView {
              let header = collectionView.dequeueReusableSupplementaryView(
                  ofKind: kind,
                  withReuseIdentifier: "FilterSectionHeader",
                  for: indexPath) as! FilterSectionHeaderView
              guard let sec = FilterSection(rawValue: indexPath.section) else { return header }
              // ✅ Colours section hides header — ColorSectionCell has its own "Colours" label
              header.configure(title: sec == .colours ? nil : sectionTitles[sec.rawValue])
              return header
          }
       
          func collectionView(_ collectionView: UICollectionView,
                              didSelectItemAt indexPath: IndexPath) {
              guard let sec = FilterSection(rawValue: indexPath.section),
                    sec != .colours else { return }
              switch sec {
              case .availability:
                  let val = availabilityOptions[indexPath.item]
                  workingFilter.availability = workingFilter.availability == val ? "" : val
              case .fabrics:   toggle(&workingFilter.fabrics,   value: fabricOptions[indexPath.item])
              case .occasions: toggle(&workingFilter.occasions, value: occasionOptions[indexPath.item])
              case .season:    toggle(&workingFilter.seasons,   value: seasonOptions[indexPath.item])
              case .brand:     toggle(&workingFilter.brands,    value: brandOptions[indexPath.item])
              default: break
              }
              collectionView.reloadSections(IndexSet(integer: indexPath.section))
          }
       
          private func toggle(_ array: inout [String], value: String) {
              if array.contains(value) { array.removeAll { $0 == value } }
              else { array.append(value) }
          }
       
          // MARK: - Layout
       
          private func createLayout() -> UICollectionViewCompositionalLayout {
              let config = UICollectionViewCompositionalLayoutConfiguration()
              config.interSectionSpacing = 14
       
              let layout = UICollectionViewCompositionalLayout(
                  sectionProvider: { [weak self] sectionIndex, _ in
                      guard let self, let sec = FilterSection(rawValue: sectionIndex) else { return nil }
                      return sec == .colours
                          ? self.colourSectionLayout()
                          : self.chipSectionLayout(for: sec)
                  },
                  configuration: config
              )
       
              layout.register(FilterCardBackground.self,
                              forDecorationViewOfKind: "filter-card-background")
              return layout
          }
       
          private func chipSectionLayout(for sec: FilterSection) -> NSCollectionLayoutSection {
              let item = NSCollectionLayoutItem(
                  layoutSize: .init(widthDimension: .estimated(chipWidth(for: sec)),
                                    heightDimension: .absolute(44)))

              let group = NSCollectionLayoutGroup.horizontal(
                  layoutSize: .init(widthDimension: .fractionalWidth(1),
                                    heightDimension: .estimated(44)),
                  subitems: [item])
              group.interItemSpacing = .fixed(8)
    
              let section = NSCollectionLayoutSection(group: group)
              section.interGroupSpacing = 10
              section.contentInsets = .init(top: 12, leading: 16, bottom: 22, trailing: 16)
    
              let bg = NSCollectionLayoutDecorationItem.background(elementKind: "filter-card-background")
              bg.contentInsets = .init(top: 0, leading: 8, bottom: 0, trailing: 8)
              section.decorationItems = [bg]
    
              let header = NSCollectionLayoutBoundarySupplementaryItem(
                  layoutSize: .init(widthDimension: .fractionalWidth(1),
                                    heightDimension: .absolute(44)),
                  elementKind: UICollectionView.elementKindSectionHeader,
                  alignment: .top)
              header.zIndex = 2
              section.boundarySupplementaryItems = [header]
    
              return section
          }

          private func chipWidth(for section: FilterSection) -> CGFloat {
              switch section {
              case .season:
                  return 132
              case .availability:
                  return 160
              case .brand:
                  return 108
              default:
                  return 112
              }
          }
       
          private func colourSectionLayout() -> NSCollectionLayoutSection {
              let item = NSCollectionLayoutItem(
                  layoutSize: .init(widthDimension: .fractionalWidth(1),
                                    heightDimension: .absolute(170)))
              let group = NSCollectionLayoutGroup.vertical(
                  layoutSize: .init(widthDimension: .fractionalWidth(1),
                                    heightDimension: .absolute(170)),
                  subitems: [item])
              let section = NSCollectionLayoutSection(group: group)
              section.contentInsets = .init(top: 6, leading: 12, bottom: 16, trailing: 12)
              return section
          }

          private func applyTheme() {
              let color = WardrobeTheme.background(traitCollection)
              view.backgroundColor = color
              collectionView?.backgroundColor = color
              navigationController?.view.backgroundColor = color
          }
      }
       
      // MARK: - FilterCardBackground
      // Solid card background for the filter sheet.
       
      final class FilterCardBackground: UICollectionReusableView {
       
          override init(frame: CGRect) {
              super.init(frame: frame)
              layer.cornerRadius = 20
              layer.cornerCurve = .continuous
              layer.masksToBounds = true
              updateTheme()
          }
       
          required init?(coder: NSCoder) { fatalError() }

          override func layoutSubviews() {
              super.layoutSubviews()
              updateTheme()
          }

          private func updateTheme() {
              applyGlassCard(self, cornerRadius: 20)
          }
      }
       
      // MARK: - FilterSectionHeaderView
      // Consistent SF Pro section headings.
       
      final class FilterSectionHeaderView: UICollectionReusableView {
       
          private let label = UILabel()
       
          override init(frame: CGRect) {
              super.init(frame: frame)
              backgroundColor = .clear
       
              label.font      = UIFont.systemFont(ofSize: 14, weight: .bold)
              label.textColor = WardrobeTheme.title(traitCollection).withAlphaComponent(0.85)
              label.translatesAutoresizingMaskIntoConstraints = false
              addSubview(label)
       
              NSLayoutConstraint.activate([
                  label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
                  label.centerYAnchor.constraint(equalTo: centerYAnchor)
              ])
          }
       
          required init?(coder: NSCoder) { fatalError() }
       
          func configure(title: String?) {
              label.text = title?.uppercased()
              label.textColor = WardrobeTheme.title(traitCollection).withAlphaComponent(0.85)
              isHidden   = title == nil
          }
      }
