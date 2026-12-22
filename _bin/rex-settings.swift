import AppKit

let domain = "com.superlogical.rex"
let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("../rex/.config/rex").standardizedFileURL
let settingsFile = directory.appendingPathComponent("settings.json")
let themesFile = directory.appendingPathComponent("themes.json")
let themesKey = "Workspace.customThemes"

// Keep local state and one-time migrations out of the shared UI preferences.
func isPortable(_ key: String) -> Bool {
    switch key {
    case "Workspace.lastFocusedSession", "Workspace.launchKeyboardLayoutID",
         "Workspace.activityGroupingResetToPriority":
        return false
    default:
        return key.hasPrefix("Workspace.")
    }
}

func fail(_ message: String) -> Never {
    fputs("Error: \(message)\n", stderr)
    exit(1)
}

func prettyJSON(_ value: Any) throws -> Data {
    try JSONSerialization.data(withJSONObject: value, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) + Data([10])
}

// Rex stores its imported themes together as a JSON array inside plist data.
func themes(_ value: Any) throws -> [[String: Any]] {
    guard let data = value as? Data,
          let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
          Set(rows.compactMap { $0["id"] as? String }).count == rows.count else {
        fail("Unrecognized Rex theme format. No settings changed.")
    }
    return rows
}

do {
    let current = UserDefaults.standard.persistentDomain(forName: domain) ?? [:]
    switch CommandLine.arguments.last {
    case "backup":
        var settings = current.filter { isPortable($0.key) }
        guard !settings.isEmpty else { fail("No portable Rex settings found. Backup unchanged.") }
        let imported = try settings.removeValue(forKey: themesKey).map(themes) ?? []
        guard JSONSerialization.isValidJSONObject(settings) else {
            fail("Rex settings contain a value that cannot be saved as JSON. Backup unchanged.")
        }
        let settingsData = try prettyJSON(settings)
        let themesData = try prettyJSON(imported)
        try themesData.write(to: themesFile, options: .atomic)
        try settingsData.write(to: settingsFile, options: .atomic)
        print("Saved \(settings.count) settings and \(imported.count) custom theme(s) to \(directory.path)")

    case "restore":
        guard NSRunningApplication.runningApplications(withBundleIdentifier: domain).isEmpty else {
            fail("Quit Rex and run rex-restore from another terminal.")
        }
        let data = try Data(contentsOf: settingsFile)
        guard var settings = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              settings[themesKey] == nil, settings.keys.allSatisfy(isPortable),
              PropertyListSerialization.propertyList(settings, isValidFor: .binary) else {
            fail("Invalid or unsupported Rex settings in \(settingsFile.path)")
        }
        let imported = try themes(Data(contentsOf: themesFile))
        guard !settings.isEmpty || !imported.isEmpty else { fail("Empty Rex backup.") }
        if !imported.isEmpty {
            let ids = Set(imported.compactMap { $0["id"] as? String })
            let existing = try current[themesKey].map(themes) ?? []
            let local = existing.filter { !ids.contains($0["id"] as! String) }
            settings[themesKey] = try JSONSerialization.data(withJSONObject: imported + local, options: .sortedKeys)
        }
        CFPreferencesSetMultiple(settings as CFDictionary, nil, domain as CFString,
                                 kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        guard CFPreferencesAppSynchronize(domain as CFString) else { fail("Could not save Rex preferences.") }
        print("Restored \(settings.count) settings. You can now open Rex.")

    default:
        fail("Use _bin/rex-backup or _bin/rex-restore.")
    }
} catch {
    fail(error.localizedDescription)
}
