import SwiftUI
import UserNotifications

// MARK: - Shows reminders even while the app is open
final class ReminderDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    static let shared = ReminderDelegate()

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

// MARK: - Root screen (VStack of: input card + 3 sections)
struct ContentView: View {

    // State (the @State lines from the sketch)
    @State private var outfits: [OutfitItem] = []
    @State private var newOutfit: String = ""
    @State private var isEventDay: Bool = false
    @State private var occasion: Occasion = .casual
    @State private var date: Date = Date()

    // Reminder state
    @State private var remindMe: Bool = false
    @State private var reminderTime: Date =
        Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var reminders: [OutfitItem.ID: Date] = [:]   // outfit id -> fire date
    @State private var alertMessage: String = ""
    @State private var showAlert: Bool = false

    // Derived lists
    private var eventDayOutfits: [Binding<OutfitItem>] {
        $outfits.filter { $0.wrappedValue.isEventDay && !$0.wrappedValue.isWorn }
    }
    private var plannedOutfits: [Binding<OutfitItem>] {
        $outfits.filter { !$0.wrappedValue.isEventDay && !$0.wrappedValue.isWorn }
    }
    private var wornOutfits: [Binding<OutfitItem>] {
        $outfits.filter { $0.wrappedValue.isWorn }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    inputCard
                    section("👗 Event Day Outfits", eventDayOutfits)
                    section("🗓️ Planned Outfits", plannedOutfits)
                    section("✅ Worn Outfits", wornOutfits)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Outfit Planner")
            .alert("Reminder not set", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .onAppear {
                UNUserNotificationCenter.current().delegate = ReminderDelegate.shared
            }
        }
    }

    private func section(_ title: String, _ items: [Binding<OutfitItem>]) -> some View {
        OutfitSection(title: title,
                      outfits: items,
                      reminders: reminders,
                      onToggleReminder: toggleReminder,
                      onCancelReminder: cancelReminder,
                      onDelete: delete)
    }

    // MARK: Input card  (HStack { TextField, Toggle } + Add button)
    private var inputCard: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("Outfit name, e.g. Blue blazer + jeans", text: $newOutfit)
                    .textFieldStyle(.roundedBorder)

                Toggle("Event day", isOn: $isEventDay)
                    .labelsHidden()
                Text("Event").font(.caption)
            }

            HStack {
                Picker("Occasion", selection: $occasion) {
                    ForEach(Occasion.allCases) { o in
                        Text("\(o.emoji) \(o.rawValue)").tag(o)
                    }
                }
                .pickerStyle(.menu)

                Spacer()

                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
            }

            HStack {
                Toggle("Remind me", isOn: $remindMe)
                    .fixedSize()

                Spacer()

                DatePicker("Reminder time", selection: $reminderTime,
                           displayedComponents: .hourAndMinute)
                    .labelsHidden()
            }

            Button {
                addOutfit()
            } label: {
                Text("Add")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(newOutfit.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 5)
    }

    // MARK: Actions
    private func addOutfit() {
        let name = newOutfit.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let item = OutfitItem(title: name,
                              occasion: occasion,
                              date: date,
                              isEventDay: isEventDay)
        outfits.append(item)
        if remindMe {
            Task { await setReminder(for: item) }
        }
        newOutfit = ""
        isEventDay = false
        remindMe = false
    }

    private func delete(_ item: OutfitItem) {
        cancelReminder(item)
        outfits.removeAll { $0.id == item.id }
    }

    // MARK: Reminders
    private func toggleReminder(_ item: OutfitItem) {
        if let fireDate = reminders[item.id], fireDate > Date() {
            cancelReminder(item)
        } else {
            Task { await setReminder(for: item) }
        }
    }

    private func setReminder(for item: OutfitItem) async {
        // Combine the outfit's date with the chosen time
        let calendar = Calendar.current
        var parts = calendar.dateComponents([.year, .month, .day], from: item.date)
        let time = calendar.dateComponents([.hour, .minute], from: reminderTime)
        parts.hour = time.hour
        parts.minute = time.minute

        guard let fireDate = calendar.date(from: parts), fireDate > Date() else {
            fail("That date and time has already passed. Pick a later time, then tap the bell on the outfit.")
            return
        }

        let center = UNUserNotificationCenter.current()
        do {
            guard try await center.requestAuthorization(options: [.alert, .sound]) else {
                fail("Notifications are off. Turn them on for this app in Settings.")
                return
            }

            // The outfit may have been deleted or worn while the permission prompt was open
            guard outfits.contains(where: { $0.id == item.id && !$0.isWorn }) else { return }

            let content = UNMutableNotificationContent()
            content.title = "\(item.occasion.emoji) Outfit reminder"
            content.body = "Today's \(item.occasion.rawValue) outfit: \(item.title)"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            let request = UNNotificationRequest(identifier: reminderID(item),
                                                content: content,
                                                trigger: trigger)
            try await center.add(request)
            reminders[item.id] = fireDate
        } catch {
            fail(error.localizedDescription)
        }
    }

    private func cancelReminder(_ item: OutfitItem) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [reminderID(item)])
        reminders[item.id] = nil
    }

    private func reminderID(_ item: OutfitItem) -> String {
        "outfit-\(item.id)"
    }

    private func fail(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

// MARK: - Section (VStack → list of rows)
struct OutfitSection: View {
    let title: String
    let outfits: [Binding<OutfitItem>]
    let reminders: [OutfitItem.ID: Date]
    let onToggleReminder: (OutfitItem) -> Void
    let onCancelReminder: (OutfitItem) -> Void
    let onDelete: (OutfitItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            if outfits.isEmpty {
                Text("Nothing here yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.vertical, 4)
            } else {
                ForEach(outfits) { $item in
                    OutfitRow(item: $item,
                              reminder: reminders[item.id],
                              onToggleReminder: { onToggleReminder(item) },
                              onCancelReminder: { onCancelReminder(item) },
                              onDelete: { onDelete(item) })
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 5)
    }
}

// MARK: - Row (HStack: Text + Buttons)  — uses @Binding
struct OutfitRow: View {
    @Binding var item: OutfitItem
    let reminder: Date?
    let onToggleReminder: () -> Void
    let onCancelReminder: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(item.occasion.emoji) \(item.title)")
                    .strikethrough(item.isWorn)
                Text(item.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                if let reminder, reminder > Date() {
                    Text("Reminder at \(reminder.formatted(date: .omitted, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }

            Spacer()

            // Reminder on/off (hidden once worn)
            if !item.isWorn {
                Button(action: onToggleReminder) {
                    Image(systemName: (reminder ?? .distantPast) > Date() ? "bell.fill" : "bell")
                        .foregroundColor(.blue)
                }
            }

            // Event day on/off (the "urgent" button)
            Button {
                item.isEventDay.toggle()
            } label: {
                Image(systemName: item.isEventDay ? "star.fill" : "star")
                    .foregroundColor(.orange)
            }

            // Worn / not worn (the "complete/incomplete" button)
            Button {
                if !item.isWorn { onCancelReminder() }
                item.isWorn.toggle()
            } label: {
                Image(systemName: item.isWorn ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(.green)
            }

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
            }
        }
        .buttonStyle(.borderless)
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
