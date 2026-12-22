//
//  PferdNameTests.swift
//  HippominderLilly2Tests
//
//  Autor: Mathias Hubrich & Claude (Anthropic)
//  Erstellt: 22. Dezember 2026
//
//  Beschreibung: Was beim Anlegen und Umbenennen als Name durchgeht
//

import XCTest
@testable import Hippominder

final class PferdNameTests: XCTestCase {

    func testLeerzeichenAmRandFallenWeg() {
        XCTAssertEqual(Horse.bereinigterName("  Bina \n"), "Bina")
    }

    func testLeerzeichenInDerMitteBleiben() {
        XCTAssertEqual(Horse.bereinigterName("Binas Tochter"), "Binas Tochter")
    }

    func testLeererNameWirdAbgelehnt() {
        XCTAssertNil(Horse.bereinigterName(""))
        XCTAssertNil(Horse.bereinigterName(" \n "))
    }
}
