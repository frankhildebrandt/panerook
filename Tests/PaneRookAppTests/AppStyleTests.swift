import AppKit
import XCTest
@testable import PaneRookApp

final class AppStyleTests: XCTestCase {
    func testDialogAcceptButtonsAreDrawnAsPrimaryAction() {
        _ = NSApplication.shared
        let accept = NSButton(title: "Kopieren", target: nil, action: nil)
        let cancel = NSButton(title: "Abbrechen", target: nil, action: nil)
        ContextCommands.configure(accept, id: "dialog.accept")
        ContextCommands.configure(cancel, id: "dialog.cancel")
        XCTAssertNotNil(accept.bezelColor, "Without a key equivalent the accept button needs a tint to stand out")
        XCTAssertNil(cancel.bezelColor)
        XCTAssertEqual(accept.keyEquivalent, "", "Shortcuts stay with the remappable dialog dispatcher")
    }

    func testPathFieldsKeepTheFolderNameVisible() {
        let field = NSTextField()
        AppStyle.configurePathField(field)
        XCTAssertEqual(field.lineBreakMode, .byTruncatingHead)
        XCTAssertEqual(field.cell?.isScrollable, false)
    }

    func testTableLabelsCenterTheirTextInTallRows() throws {
        let label = AppStyle.tableLabel("README.md")
        let cell = try XCTUnwrap(label.cell as? VerticallyCenteredTextFieldCell)
        let row = NSRect(x: 0, y: 0, width: 200, height: 30)
        let text = cell.drawingRect(forBounds: row)
        XCTAssertLessThan(text.height, row.height)
        XCTAssertEqual(text.midY, row.midY, accuracy: 1.5)
    }
}
