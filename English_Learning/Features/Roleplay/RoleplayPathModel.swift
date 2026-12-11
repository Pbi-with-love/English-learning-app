import Foundation
import Observation

/// Manages unit progression, node selection popover, and active lesson presentation on the Learn path.
@MainActor
@Observable
final class RoleplayPathModel {
    var units: [PathUnit]
    var streakDays: Int
    var selectedNodeId: String?
    var activeLesson: RoleplayLesson?

    init(
        units: [PathUnit] = RoleplayMock.units,
        streakDays: Int = 7
    ) {
        self.units = units
        self.streakDays = streakDays
    }

    var selectedNode: PathLessonNode? {
        guard let selectedNodeId else { return nil }
        for unit in units {
            if let node = unit.lessons.first(where: { $0.id == selectedNodeId }) {
                return node
            }
        }
        return nil
    }

    func selectNode(_ nodeId: String) {
        selectedNodeId = nodeId
    }

    func dismissPopover() {
        selectedNodeId = nil
    }

    func startLesson(for nodeId: String) {
        guard let node = units.flatMap(\.lessons).first(where: { $0.id == nodeId }),
              node.state != .locked else {
            return
        }
        selectedNodeId = nil
        activeLesson = RoleplayMock.lesson(for: nodeId)
    }

    func completeLesson(id: String) {
        for unitIndex in units.indices {
            guard let lessonIndex = units[unitIndex].lessons.firstIndex(where: { $0.id == id }) else {
                continue
            }
            let wasCurrent = units[unitIndex].lessons[lessonIndex].state == .current
            units[unitIndex].lessons[lessonIndex].state = .completed

            if wasCurrent {
                unlockNextLesson(afterUnit: unitIndex, lessonIndex: lessonIndex)
            }
            activeLesson = nil
            return
        }
        activeLesson = nil
    }

    private func unlockNextLesson(afterUnit unitIndex: Int, lessonIndex: Int) {
        let nextInUnit = lessonIndex + 1
        if units[unitIndex].lessons.indices.contains(nextInUnit) {
            if units[unitIndex].lessons[nextInUnit].state == .locked {
                units[unitIndex].lessons[nextInUnit].state = .current
            }
            return
        }

        let nextUnit = unitIndex + 1
        if units.indices.contains(nextUnit), !units[nextUnit].lessons.isEmpty {
            if units[nextUnit].lessons[0].state == .locked {
                units[nextUnit].lessons[0].state = .current
            }
        }
    }
}
