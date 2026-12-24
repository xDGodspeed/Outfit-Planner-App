👗 Outfit Planner

A simple and intuitive Outfit Planner iOS application built using SwiftUI that helps users organize their outfits, plan what to wear for upcoming occasions, track worn outfits, and receive timely reminders.

✨ Features
Add Outfits: Add outfits with a custom name and planned date.
Event Day Outfits: Mark important outfits for special events or occasions.
Occasion Selection: Categorize outfits based on occasions.
Date Selection: Choose the date on which you plan to wear an outfit.
Outfit Reminders: Set notifications to remind you about planned outfits.
Reminder Management: Enable or disable reminders for individual outfits.
Track Worn Outfits: Mark outfits as worn when you have used them.
Delete Outfits: Remove outfits that are no longer needed.
Organized Sections: Automatically organize outfits into three categories:
👗 Event Day Outfits
🗓️ Planned Outfits
✅ Worn Outfits
Notifications: Receive local notifications even when the app is running in the background.
🛠️ Technologies Used
Swift – Programming language.
SwiftUI – User interface framework.
UserNotifications – Local notification and reminder management.
State Management – @State and @Binding property wrappers.
NavigationStack – Navigation and screen structure.
📱 App Structure

The application is organized into three main SwiftUI views:

Component	Description
ContentView	Main screen, outfit management, and reminder logic.
OutfitSection	Displays outfits grouped into different categories.
OutfitRow	Displays individual outfit details and action buttons.
ReminderDelegate	Handles notification presentation while the app is open.

The application also uses supporting models:

OutfitItem – Represents an individual outfit.
Occasion – Defines the available outfit occasions.
🚀 Getting Started
Prerequisites
macOS with Xcode installed.
Swift-compatible iOS development environment.
iOS Simulator or a physical iPhone.
Basic knowledge of Swift and SwiftUI.
Installation
Clone this repository:
bash
git clone <your-repository-url>
Navigate to the project directory:
bash
cd OutfitPlanner
Open the Xcode project:
bash
open OutfitPlanner.xcodeproj
Select an iOS Simulator or connect your iPhone.
Build and run the application using Cmd + R.
🔔 Notification Permissions

The app uses Apple's UserNotifications framework to schedule local outfit reminders.

Notification permission is requested when a reminder is scheduled.
Users must allow notifications to receive reminders.
Notifications display a title, outfit occasion, and outfit name.
Notifications can appear while the app is open, provided notification presentation is enabled.

Note: If notification permissions are denied, enable them manually from the iPhone's Settings app.

📖 How to Use
Enter an outfit name in the text field.
Select whether the outfit is for an event day.
Choose the occasion.
Select the planned date.
Enable Remind me if you want a notification.
Choose your preferred reminder time.
Tap Add to save the outfit.
Managing Outfits
Tap the Bell icon to enable or cancel a reminder.
Tap the Star icon to mark or unmark an event day outfit.
Tap the Checkmark icon to mark an outfit as worn or unworn.
Tap the Trash icon to delete an outfit.
📂 Project Structure
text
OutfitPlanner/
│
├── OutfitPlannerApp.swift
├── ContentView.swift
├── Models/
│   ├── OutfitItem.swift
│   └── Occasion.swift
│
└── Assets.xcassets/


The structure above is a suggested organization; your actual Xcode project may differ.

🔮 Future Improvements
Save outfits permanently using SwiftData or Core Data.
Add outfit photos.
Support editing existing outfits.
Add calendar integration.
Provide weekly and monthly outfit planning.
Add custom notification messages.
Support dark mode.
Add outfit recommendations based on weather.
🤝 Contributing

Contributions, suggestions, and improvements are welcome!

Fork the repository.
Create a new feature branch.
Commit your changes.
Push your branch.
Open a Pull Request.


