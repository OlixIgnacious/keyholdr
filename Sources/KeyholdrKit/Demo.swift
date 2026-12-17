import Foundation

/// Demo mode: launch with `--demo` (the app) or `KEYHOLDR_DEMO=1` (app or CLI) to try
/// Keyholdr with sample keys and notes. Nothing real is read or written:
///
/// - key and note files live in a throwaway folder in the temp directory, rebuilt at launch;
/// - secrets live in memory instead of the Keychain (no Keychain items, no prompts);
/// - Touch ID is skipped, so a tour or a screen recording isn't interrupted.
///
/// The secrets are obviously fake, so a copied value can't be mistaken for a real one.
public enum Demo {
    public static var isActive: Bool {
        getenv("KEYHOLDR_DEMO").map { String(cString: $0) == "1" } ?? false
    }

    static var directory: URL {
        URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            .appendingPathComponent("Keyholdr-Demo", isDirectory: true)
    }

    /// Rebuilds the sample vault from scratch. Call once at launch, before any storage use.
    public static func reset() {
        guard isActive else { return }
        let fm = FileManager.default
        try? fm.removeItem(at: directory)
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)

        let keys = samples.map(\.item)
        if let data = try? JSONEncoder().encode(keys) {
            try? data.write(to: directory.appendingPathComponent("keys.json"), options: .atomic)
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(sampleNotes) {
            try? data.write(to: directory.appendingPathComponent("notes.json"), options: .atomic)
        }
        DemoVault.shared.reload(from: samples)
    }

    private static func ago(days: Double) -> Date { Date().addingTimeInterval(-days * 86_400) }

    struct Sample {
        let item: KeyItem
        let secret: String
    }

    // Fixed ids so the in-memory vault and keys.json always agree.
    static var samples: [Sample] { [
        sample("D0000001-0000-4000-8000-000000000001", "OpenAI", "prod-backend", ["ai", "prod"], 3, "sk-demo-openai-0000000000000000"),
        sample("D0000001-0000-4000-8000-000000000002", "Stripe", "live · billing", ["payments", "prod"], 12, "sk_demo_stripe_00000000000000"),
        sample("D0000001-0000-4000-8000-000000000003", "GitHub", "ci-deploy", ["ci"], 41, "ghp_demo000000000000000000000000"),
        sample("D0000001-0000-4000-8000-000000000004", "Supabase", "service-role", ["db"], 2, "sb_demo_service_role_000000000"),
        sample("D0000001-0000-4000-8000-000000000005", "Anthropic", "research", ["ai"], 27, "sk-ant-demo-0000000000000000"),
        sample("D0000001-0000-4000-8000-000000000006", "AWS", "staging (rotate me)", ["cloud", "staging"], 230, "AKIADEMO000000000000"),
    ] }

    private static func sample(_ id: String, _ platform: String, _ label: String, _ tags: [String], _ days: Double, _ secret: String) -> Sample {
        Sample(item: KeyItem(id: UUID(uuidString: id)!, platform: platform, label: label, tags: tags, dateCreated: ago(days: days)),
               secret: secret)
    }

    static var sampleNotes: [NoteItem] {
        [
            NoteItem(id: UUID(uuidString: "D0000002-0000-4000-8000-000000000001")!,
                     text: "Rotation checklist\nAWS staging key is 230 days old. Rotate, update CI, delete the old one.",
                     createdAt: ago(days: 4), updatedAt: ago(days: 1)),
            NoteItem(id: UUID(uuidString: "D0000002-0000-4000-8000-000000000002")!,
                     text: "Webhook URLs\nStripe: /hooks/stripe\nGitHub: /hooks/github",
                     createdAt: ago(days: 9), updatedAt: ago(days: 6)),
        ]
    }
}

/// In-memory stand-in for the Keychain while demo mode is on.
final class DemoVault: @unchecked Sendable {
    static let shared = DemoVault()
    private let lock = NSLock()
    private var secrets: [String: String] = [:]

    func reload(from samples: [Demo.Sample]) {
        lock.lock(); defer { lock.unlock() }
        secrets = Dictionary(uniqueKeysWithValues: samples.map { ($0.item.id.uuidString, $0.secret) })
    }

    func secret(for id: UUID) -> String? {
        lock.lock(); defer { lock.unlock() }
        return secrets[id.uuidString]
    }

    func set(_ secret: String, for id: UUID) {
        lock.lock(); defer { lock.unlock() }
        secrets[id.uuidString] = secret
    }

    func remove(_ id: UUID) {
        lock.lock(); defer { lock.unlock() }
        secrets[id.uuidString] = nil
    }
}
