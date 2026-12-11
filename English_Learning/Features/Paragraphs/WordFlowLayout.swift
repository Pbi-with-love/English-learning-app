import SwiftUI

/// Wrapping flow layout arranging interactive word tokens cleanly across lines.
struct WordFlowLayout: Layout {
    var horizontalSpacing: CGFloat = AppSpacing.xs
    var rowSpacing: CGFloat = -AppSpacing.xs

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let lines = arrangeLines(maxWidth: maxWidth, subviews: subviews)

        var totalHeight: CGFloat = 0
        var widestLine: CGFloat = 0

        for (index, line) in lines.enumerated() {
            totalHeight += line.height
            if index + 1 < lines.count {
                totalHeight += rowSpacing
            }
            widestLine = max(widestLine, line.width)
        }

        let resolvedWidth = proposal.width ?? widestLine
        return CGSize(width: resolvedWidth, height: max(0, totalHeight))
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let lines = arrangeLines(maxWidth: bounds.width, subviews: subviews)
        var currentY = bounds.minY

        for line in lines {
            var currentX = bounds.minX
            for item in line.items {
                let yOffset = currentY + (line.height - item.size.height) / 2
                item.subview.place(
                    at: CGPoint(x: currentX, y: yOffset),
                    proposal: ProposedViewSize(item.size)
                )
                currentX += item.size.width + horizontalSpacing
            }
            currentY += line.height + rowSpacing
        }
    }

    private struct LineItem {
        let subview: LayoutSubview
        let size: CGSize
    }

    private struct Line {
        var items: [LineItem] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrangeLines(maxWidth: CGFloat, subviews: Subviews) -> [Line] {
        var lines: [Line] = []
        var currentLine = Line()

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let neededWidth = currentLine.items.isEmpty
                ? size.width
                : currentLine.width + horizontalSpacing + size.width

            if !currentLine.items.isEmpty, neededWidth > maxWidth {
                lines.append(currentLine)
                currentLine = Line(items: [LineItem(subview: subview, size: size)], width: size.width, height: size.height)
            } else {
                currentLine.items.append(LineItem(subview: subview, size: size))
                currentLine.width = neededWidth
                currentLine.height = max(currentLine.height, size.height)
            }
        }

        if !currentLine.items.isEmpty {
            lines.append(currentLine)
        }

        return lines
    }
}
