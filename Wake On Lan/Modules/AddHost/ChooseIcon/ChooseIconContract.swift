//
//  ChooseIconContract.swift
//  Wake on LAN
//
//  Created by Dmitry Stavitsky on 28.05.2020.
//  Copyright © 2020 Vladislav Lisianskii. All rights reserved.
//

import WOLSharedProtocolsAndModels

protocol ChooseIconViewInput: AnyObject {
    var presenter: ChooseIconViewOutput? { get set }

    func reloadCollectionViewLayout()

    func updateIconViewHeight()
}

protocol ChooseIconViewOutput {
    var tableManager: ChooseIconTableManager { get }

    func viewDidLoad(_ view: ChooseIconViewInput)

    func viewWillLayoutSubviews(_ view: ChooseIconViewInput)
}

// MARK: - Module delegate

@MainActor
public protocol ChooseIconModuleOutput: AnyObject {
    /// The icon the form holds now.
    var selectedIcon: IconModel { get }

    func chooseIconModuleDidSelectIcon(_ iconModel: IconModel)
}
