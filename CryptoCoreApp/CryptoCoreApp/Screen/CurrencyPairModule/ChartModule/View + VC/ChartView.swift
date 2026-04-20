//
//  ChartView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

final class ChartView: UIView {
    var onSelectCandle: ((Int) -> Void)?
    var onLongPressCandle: ((Int) -> Void)?

    private(set) var candles: [CandleModel] = []
    private(set) var selectedIndex: Int = 0

    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: CandleCollectionViewLayout())
    
    private let lineChartView = LineChartView()
    private let chartModeStack = UIStackView()
    private let candlesModeButton = UIButton(type: .system)
    private let lineModeButton = UIButton(type: .system)
    private var displayMode: ChartDisplayMode = .candles 

    private let pairLabel = UILabel()
    private let openLabel = UILabel()
    private let closeLabel = UILabel()
    private let highLabel = UILabel()
    private let lowLabel = UILabel()
    private let recommendationTitleLabel = UILabel()
    private let recommendationValueLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUIChartView()
        setupUILineChart()
        setupConstraintsChartView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateCandles(_ candles: [CandleModel]) {
        self.candles = candles
        collectionView.reloadData()
        lineChartView.setPrices(candles.map(\.closeCandel))
    }

    func updateSelectedIndex(_ index: Int) {
        selectedIndex = index
        collectionView.reloadData()
        
    }

    func updatePairTitle(base: String, counter: String) {
        pairLabel.text = "\(base)/\(counter)"
    }

    func updateSelectedCandleInfo(_ candle: CandleModel) {
        openLabel.text = "Open: \(String(format: "%.2f", candle.openCandel))"
        closeLabel.text = "Close: \(String(format: "%.2f", candle.closeCandel))"
        highLabel.text = "High: \(String(format: "%.2f", candle.highCandel))"
        lowLabel.text = "Low: \(String(format: "%.2f", candle.lowCandel))"
    }

    func updateRecommendation(_ action: TradeAction) {
        switch action {
        case .buy: recommendationValueLabel.text = "Покупать"
        case .sell: recommendationValueLabel.text = "Продавать"
        case .hold: recommendationValueLabel.text = "Ждать"
        }
    }
}

//-MARK: -UI ChartView
private extension ChartView {
    func setupUIChartView() {
        backgroundColor = Theme.colorDesignSystem.green

        addSubviewsChartView()
        setupLabelsChartView()
        setupCollectionChatrView()
    }
    
    func addSubviewsChartView() {
        addSubview(pairLabel)
        addSubview(collectionView)
        addSubview(openLabel)
        addSubview(closeLabel)
        addSubview(highLabel)
        addSubview(lowLabel)
        addSubview(recommendationTitleLabel)
        addSubview(recommendationValueLabel)
    }
    
    func setupConstraintsChartView() {
        pairLabel.translatesAutoresizingMaskIntoConstraints = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        openLabel.translatesAutoresizingMaskIntoConstraints = false
        closeLabel.translatesAutoresizingMaskIntoConstraints = false
        highLabel.translatesAutoresizingMaskIntoConstraints = false
        lowLabel.translatesAutoresizingMaskIntoConstraints = false
        recommendationTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        recommendationValueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        chartModeStack.translatesAutoresizingMaskIntoConstraints = false
        lineChartView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            pairLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 12),
            pairLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            pairLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            
            chartModeStack.topAnchor.constraint(equalTo: pairLabel.bottomAnchor, constant: 12),
            chartModeStack.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            collectionView.topAnchor.constraint(equalTo: chartModeStack.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            collectionView.heightAnchor.constraint(equalToConstant: 190),
            
            openLabel.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: 16),
            openLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            
            closeLabel.topAnchor.constraint(equalTo: openLabel.bottomAnchor, constant: 8),
            closeLabel.leadingAnchor.constraint(equalTo: openLabel.leadingAnchor),
            
            highLabel.topAnchor.constraint(equalTo: closeLabel.bottomAnchor, constant: 8),
            highLabel.leadingAnchor.constraint(equalTo: openLabel.leadingAnchor),
            
            lowLabel.topAnchor.constraint(equalTo: highLabel.bottomAnchor, constant: 8),
            lowLabel.leadingAnchor.constraint(equalTo: openLabel.leadingAnchor),
            
            recommendationTitleLabel.topAnchor.constraint(equalTo: lowLabel.bottomAnchor, constant: 20),
            recommendationTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            
            recommendationValueLabel.topAnchor.constraint(equalTo: recommendationTitleLabel.bottomAnchor, constant: 8),
            recommendationValueLabel.leadingAnchor.constraint(equalTo: recommendationTitleLabel.leadingAnchor),
            
            lineChartView.topAnchor.constraint(equalTo: collectionView.topAnchor),
            lineChartView.leadingAnchor.constraint(equalTo: collectionView.leadingAnchor),
            lineChartView.trailingAnchor.constraint(equalTo: collectionView.trailingAnchor),
            lineChartView.bottomAnchor.constraint(equalTo: collectionView.bottomAnchor),
        ])
    }
    
    func setupLabelsChartView() {
        pairLabel.textColor = .white
        pairLabel.font = Theme.fontDesignSystem.bold(size: 20)
        pairLabel.textAlignment = .center

        [openLabel, closeLabel, highLabel, lowLabel].forEach {
            $0.textColor = .white
            $0.font = Theme.fontDesignSystem.regular(size: 15)
        }

        recommendationTitleLabel.text = "Рекомендация"
        recommendationTitleLabel.textColor = .white.withAlphaComponent(0.8)
        recommendationTitleLabel.font = Theme.fontDesignSystem.medium(size: 14)

        recommendationValueLabel.textColor = .white
        recommendationValueLabel.font = Theme.fontDesignSystem.bold(size: 18)
    }
    
    func setupCollectionChatrView() {
        collectionView.backgroundColor = UIColor.black.withAlphaComponent(0.08)
        collectionView.layer.cornerRadius = 12
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(CandleCollectionViewCell.self, forCellWithReuseIdentifier: CandleCollectionViewCell.reuseIdentifier)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        collectionView.addGestureRecognizer(longPress)
    }

    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let point = gesture.location(in: collectionView)
        guard let indexPath = collectionView.indexPathForItem(at: point) else { return }
        onLongPressCandle?(indexPath.item)
    }
}

//-MARK: UI LineChartView
private extension ChartView {
    func setupUILineChart() {
        addSubviewsLineChart()
        setupButtonLineChart()
        setupLineChartView()
        setupStackViewLineChart()
        applyDisplayMode()
    }
    
    func addSubviewsLineChart() {
        addSubview(chartModeStack)
        addSubview(lineChartView)
        
        chartModeStack.addArrangedSubview(candlesModeButton)
        chartModeStack.addArrangedSubview(lineModeButton)
    }
    
    func setupButtonLineChart() {
        candlesModeButton.setImage(UIImage(systemName: "chart.bar.xaxis"), for: .normal)
        lineModeButton.setImage(UIImage(systemName: "chart.xyaxis.line"), for: .normal)
        
        candlesModeButton.tintColor = .white
        lineModeButton.tintColor = .white

        candlesModeButton.addTarget(self, action: #selector(selectCandlesMode), for: .touchUpInside)
        lineModeButton.addTarget(self, action: #selector(selectLineMode), for: .touchUpInside)
    }
    
    func setupLineChartView() {
        lineChartView.backgroundColor = UIColor.black.withAlphaComponent(0.08)
        lineChartView.layer.cornerRadius = Theme.sizeDesignSystem.CornerRadius.medium
        lineChartView.clipsToBounds = true
    }
    
    func setupStackViewLineChart() {
        chartModeStack.axis = .horizontal
        chartModeStack.spacing = Theme.spacingDesignSystem.large
        chartModeStack.alignment = .center
    }
    
    func applyDisplayMode() {
        switch displayMode {
        case .candles:
            collectionView.isHidden = false
            lineChartView.isHidden = true
            candlesModeButton.alpha = 1
            lineModeButton.alpha = 0.45
        case .line:
            collectionView.isHidden = true
            lineChartView.isHidden = false
            candlesModeButton.alpha = 0.45
            lineModeButton.alpha = 1
        }
    }
    
    @objc func selectCandlesMode() {
        displayMode = .candles
        applyDisplayMode()
    }
    
    @objc func selectLineMode() {
        displayMode = .line
        applyDisplayMode()
    }
}
