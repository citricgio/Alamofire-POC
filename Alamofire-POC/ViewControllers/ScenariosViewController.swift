//
//  ScenariosViewController.swift
//  Alamofire-POC
//
//  Created by Giovanna Micher on 03/12/26.
//

import UIKit
import Foundation

final class ScenariosViewController: UIViewController {
    
    // MARK: - Properties
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var running = false
    private var client = Client()
    private var results: [Scenario: String] = [:]
    
    // MARK: - Lifecycle
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "mTLS + DebugSwift"
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemGroupedBackground
        setupTableView()
    }
    
    // MARK: - Methods
    
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// MARK: - UITableViewDataSource

extension ScenariosViewController: UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Scenario.allCases.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Toque para simular"
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.secondaryTextProperties.color = .secondaryLabel
        content.secondaryTextProperties.numberOfLines = 0
        
        let scenario = Scenario.allCases[indexPath.row]
        
        content.text = scenario.title
        content.textProperties.color = running ? .secondaryLabel : .systemBlue
        
        var detail = scenario.expectation
        if let result = results[scenario] {
            detail += "\n" + result
        }
        content.secondaryText = detail
        
        cell.selectionStyle = running ? .none : .default
        cell.contentConfiguration = content
        return cell
    }
}


// MARK: - UITableViewDelegate

extension ScenariosViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard !running else { return }
        let scenario = Scenario.allCases[indexPath.row]
        Task {
            await run(scenario: scenario)
        }
    }
    
    private func run(scenario: Scenario) async {
        running = true
        tableView.reloadData()
        
        let result = await client.run(scenario: scenario)
        results[scenario] = result
        
        running = false
        tableView.reloadData()
    }
}
