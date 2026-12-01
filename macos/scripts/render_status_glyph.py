"""Render actual menu glyphs before/after with fictional data; never read accounts."""
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[2]
current = (root / 'macos/main.swift').read_text()
previous = subprocess.check_output(['git', 'show', 'v3.6.0:macos/main.swift'], cwd=root, text=True)
def glyph(source):
    return source[source.index('private enum MenuBarQuotaGlyph'):source.index('final class AccountUsageReader')]
colors = current[current.index('private enum UsageColors'):current.index('private enum MenuBarQuotaGlyph')]
source = 'import AppKit\n' + colors + glyph(current) + glyph(previous).replace('MenuBarQuotaGlyph', 'PreviousGlyph')
source += r'''
let image = NSImage(size: NSSize(width: 560, height: 260))
image.lockFocus()
for (column, dark) in [false, true].enumerated() {
    let origin = CGFloat(column * 280)
    let appearance = NSAppearance(named: dark ? .darkAqua : .aqua)!
    appearance.performAsCurrentDrawingAppearance {
        (dark ? NSColor(calibratedWhite: 0.13, alpha: 1) : NSColor(calibratedWhite: 0.94, alpha: 1)).setFill()
        NSBezierPath(rect: NSRect(x: origin, y: 0, width: 280, height: 260)).fill()
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.labelColor]
        (dark ? "Dark · actual AppKit glyph" : "Light · actual AppKit glyph" as NSString).draw(at: NSPoint(x: origin+16, y: 231), withAttributes: attrs)
        let states: [(String, NSColor)] = [("Idle", .systemGreen), ("Running", .systemBlue), ("Attention", .systemOrange), ("Needs you", .systemRed)]
        for (row, state) in states.enumerated() {
            let y = CGFloat(181-row*43)
            (state.0 as NSString).draw(at: NSPoint(x: origin+16,y:y+3),withAttributes:attrs)
            PreviousGlyph.image(short:nil,total:49,statusColor:state.1).draw(at:NSPoint(x:origin+108,y:y),from:.zero,operation:.sourceOver,fraction:1)
            ("→" as NSString).draw(at:NSPoint(x:origin+137,y:y+3),withAttributes:attrs)
            MenuBarQuotaGlyph.image(short:nil,total:49,statusColor:state.1).draw(at:NSPoint(x:origin+165,y:y),from:.zero,operation:.sourceOver,fraction:1)
            ("Pro 49%" as NSString).draw(at:NSPoint(x:origin+197,y:y+3),withAttributes:attrs)
        }
        ("v3.6.1 fix · fictional data · 1× point size" as NSString).draw(at:NSPoint(x:origin+16,y:14),withAttributes:[.font:NSFont.systemFont(ofSize:10),.foregroundColor:NSColor.secondaryLabelColor])
    }
}
image.unlockFocus()
let bitmap = NSBitmapImageRep(data:image.tiffRepresentation!)!
try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
'''
output = root / 'docs/assets/v3.6.1-menubar-status-preview.png'
with tempfile.TemporaryDirectory(prefix='maban-status-preview-') as directory:
    p = Path(directory) / 'main.swift'
    p.write_text(source)
    subprocess.run(['swift', str(p), str(output)], check=True)
print(output)
