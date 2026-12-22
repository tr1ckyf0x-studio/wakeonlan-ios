//
//  AboutScreenViewController.swift
//  AboutScreen
//
//  Created by Vladislav Lisianskii on 24.04.2021.
//  Copyright © 2021 Vladislav Lisianskii. All rights reserved.
//

import UIKit

public final class AboutScreenViewController: UIViewController {
    // MARK: - Properties

    var presenter: AboutScreenViewOutput?

    private lazy var legacyAboutScreenView: LegacyAboutScreenView = {
        let view = LegacyAboutScreenView()
        view.delegate = self
        return view
    }()

    // MARK: - Lifecycle

    override public func loadView() {
        view = legacyAboutScreenView
    }

    override public func viewDidLoad() {
        super.viewDidLoad()
        presenter?.viewDidLoad(self)
        setupNavigationBar()
    }
}

// MARK: - LegacyAboutScreenViewDelegate

extension AboutScreenViewController: LegacyAboutScreenViewDelegate {
    func legacyAboutScreenViewDidPressBackButton(_ view: LegacyAboutScreenView) {
        presenter?.viewDidPressBackButton(self)
    }
}

// MARK: - AboutScreenViewInput

extension AboutScreenViewController: AboutScreenViewInput {
    func configure(with viewModel: AboutScreenViewViewModel) {
        legacyAboutScreenView.configure(with: viewModel)
    }

    func displayShareApp(with appURL: String) {
        let viewController = UIActivityViewController(
            activityItems: [appURL],
            applicationActivities: nil
        )
        viewController.popoverPresentationController?.sourceView = view
        viewController.excludedActivityTypes = [.airDrop, .addToReadingList]

        present(viewController, animated: true)
    }
}

// MARK: - Private

private extension AboutScreenViewController {
    func setupNavigationBar() {
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.leftBarButtonItem = legacyAboutScreenView.backBarButton
    }
}
