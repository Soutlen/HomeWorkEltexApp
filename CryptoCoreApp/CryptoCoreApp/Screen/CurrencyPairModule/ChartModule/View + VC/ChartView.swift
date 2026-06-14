//
//  ChartView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

final class ChartView: UIView {
    private let candleCollectionView = ChartCollectionView()
    
    var onSelectCandle: ((Int) -> Void)?
    var onLongPressCandle: ((Int) -> Void)?
    
    private(set) var candles: [CandleModel] = []
    private(set) var selectedIndex: Int = 0
    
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
        setupCollectionChartView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateCandles(_ candles: [CandleModel]) {
        self.candles = candles
        candleCollectionView.configure(with: candles, selectedIndex: selectedIndex)
        lineChartView.setPrices(candles.map(\.closeCandel))
    }

    func updateSelectedIndex(_ index: Int) {
        selectedIndex = index
        candleCollectionView.configure(with: candles, selectedIndex: selectedIndex)
    }

    func updatePairTitle(base: CurrencyCode, counter: CurrencyCode) {
        pairLabel.text = "\(base.rawValue)/\(counter.rawValue)"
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
        backgroundColor = Theme.colorDesignSystem.light

        addSubviewsChartView()
        setupLabelsChartView()
        bindChartCollectionEvents()
    }
    
    func addSubviewsChartView() {
        addSubview(pairLabel)
        addSubview(candleCollectionView)
        addSubview(openLabel)
        addSubview(closeLabel)
        addSubview(highLabel)
        addSubview(lowLabel)
        addSubview(recommendationTitleLabel)
        addSubview(recommendationValueLabel)
    }
    
    func setupCollectionChartView() {
        pairLabel.translatesAutoresizingMaskIntoConstraints = false
        candleCollectionView.translatesAutoresizingMaskIntoConstraints = false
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
            
            candleCollectionView.topAnchor.constraint(equalTo: chartModeStack.bottomAnchor, constant: 12),
            candleCollectionView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            candleCollectionView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            candleCollectionView.heightAnchor.constraint(equalToConstant: 190),
            
            openLabel.topAnchor.constraint(equalTo: candleCollectionView.bottomAnchor, constant: 16),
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
            
            lineChartView.topAnchor.constraint(equalTo: candleCollectionView.topAnchor),
            lineChartView.leadingAnchor.constraint(equalTo: candleCollectionView.leadingAnchor),
            lineChartView.trailingAnchor.constraint(equalTo: candleCollectionView.trailingAnchor),
            lineChartView.bottomAnchor.constraint(equalTo: candleCollectionView.bottomAnchor),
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
    
    func bindChartCollectionEvents() {
        candleCollectionView.onSelectCandle = { [weak self] index in
            self?.onSelectCandle?(index)
        }
        candleCollectionView.onLongPressCandle = { [weak self] index in
            self?.onLongPressCandle?(index)
        }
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
            candleCollectionView.isHidden = false
            lineChartView.isHidden = true
        case .line:
            candleCollectionView.isHidden = true
            lineChartView.isHidden = false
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
