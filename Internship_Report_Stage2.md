## Internship Practice Report  
**Student:** Zhangozy Nurgazy  
**Group:** 3f-3  
**Base of Practice:** Bank CenterCredit  
**Project:** TaskFlow – iOS Task Management Application  

---

### 1. Practice Objective

The objective of this stage of internship practice was to extend the previously developed TaskFlow iOS application and move it from a minimal viable product (MVP) toward a more mature, production-like task management system. Building on the existing foundation (task creation, editing, completion tracking, lists, statistics, and MVVM with SwiftUI), the focus of this phase was to:

- Introduce a search and filtering system to make it easier to work with a growing list of items.
- Add a simple but practical priority system for tasks/records.
- Improve the user interface with Dark Mode–friendly styling and better layout.
- Refine analytics and local storage usage so that the application behaves closer to a real productivity tool.

---

### 2. Project Development Overview

In the previous internship stage, TaskFlow was implemented as an MVP: users could create, edit, and complete tasks, organize them into lists, and view basic statistics through a SwiftUI interface backed by MVVM. Navigation was already set up using `TabView` and `NavigationStack`, giving the app a clear structure.

In this new stage, the project evolved from a simple list-based tracker into a more comprehensive productivity tool. The application now supports search and filtering, a visible priority system for items, and an improved visual presentation that respects system appearance settings. In addition, the statistics screen is better integrated with the existing data model and storage layer, so that analytics correctly reflect the state of the persistent data.

From an engineering perspective, the codebase was refactored in several places to better separate concerns between the view layer, view models, and data layer. This made it easier to add new features without introducing tight coupling or duplicated logic. Overall, this phase moved TaskFlow closer to a production-quality product while still keeping the codebase understandable for a junior developer.

---

### 3. New Features Implemented

#### 3.1 Search and Filtering

A key addition in this stage was a search and filtering feature for the main list of items. Using the SwiftUI `.searchable` modifier, users can now quickly search by title or description directly from the navigation bar. The filtering logic is implemented inside the corresponding ViewModel, which maintains the full list and exposes a derived, filtered list based on the current search text.

In addition to text search, basic filtering options by priority were introduced. This combination makes the app much more convenient when the dataset grows and reflects real-world expectations for productivity applications.

#### 3.2 Priority Levels (Low / Medium / High)

Priority levels were introduced to help users focus on the most important work. Each item now has a `priority` property (Low, Medium, High), which is displayed visually in the list using colored labels and small indicators.

Users can select the priority when creating or editing an item, and high-priority entries are emphasized in the interface. This change required updates both in the data model and in the view models to support priority-based operations, as well as UI updates to display the new information clearly.

#### 3.3 Dark Mode Support and UI Improvements

The UI was updated to properly support system Dark Mode. Colors were adapted to use semantic system colors (such as `systemBackground`, `secondarySystemBackground`, `.primary`, and `.secondary`) instead of hard-coded values. This ensures that the interface automatically adapts to the user’s system appearance settings.

Layout spacing, typography, and grouping of elements were also improved to enhance readability. Components such as list rows and summary cards use consistent padding and corner radii, making the overall design cleaner and closer to Apple’s Human Interface Guidelines.

#### 3.4 Improved Statistics and Dashboard Integration

The statistics screen was refined to provide more insightful analytics based on the existing data. Summary cards now clearly present totals and balances using consistent currency formatting and color coding, and the monthly overview is displayed with structured views that remain readable in both Light and Dark Mode.

The analytics logic remains in the ViewModel layer, which computes aggregates from the persistent data. This integration ensures that statistics automatically update when the underlying records change.

#### 3.5 Persistent Local Storage Usage

The application already used local storage to persist user data. In this phase, the usage of the storage layer was validated and slightly refined so that newly added properties (such as priority) are also saved and restored. The storage is implemented via a dedicated service that works with `UserDefaults` and JSON encoding/decoding of models.

By centralizing persistence in one service and keeping access to it behind repositories and use cases, the app maintains a clean separation between presentation and data layers, which is important for future extensions.

#### 3.6 Performance and Code Clean-up

As the app evolved, some performance and code-structure improvements were applied. Where possible, view models now expose derived properties (such as filtered lists) instead of duplicating logic in multiple views. SwiftUI views were broken down into smaller, reusable components, which reduces redundant rendering work and improves maintainability.

Several helper methods and formatting functions were kept private inside views, so that the public API of view models and models remains focused. These steps do not drastically change the architecture, but they make everyday development and debugging significantly more comfortable.

---

### 4. Technologies and Tools

The following technologies and tools were used:

- **Swift**: The main programming language for the iOS application, used for implementing business logic, models, services, and view models.
- **SwiftUI**: The declarative UI framework used to build all screens, including task lists, details, calendar view, and the statistics dashboard. It allowed rapid iteration and clear separation of state and view.
- **MVVM (Model–View–ViewModel)**: The core architectural pattern of TaskFlow. Models represent task data, view models handle presentation logic and state, and views declare the UI based on observable properties.
- **UserNotifications Framework**: Used to request notification permissions and schedule, update, and cancel local notifications for task reminders.
- **Local Storage (UserDefaults / CoreData or similar)**: Applied to persist tasks, user settings, and preferences so that the application state survives app restarts.
- **Xcode and iOS Simulator**: The primary development and testing tools for building, running, and debugging the application on different simulated devices.
- **Git and GitHub**: Used for version control, branching, and publishing the project source code, enabling a professional development workflow.

---

### 5. Architecture Improvements

The previous stage already used MVVM, but the architecture was simplified and not fully modular. In this phase, the following improvements were made:

- **Layered Structure**: The project was organized into clear layers: Models, ViewModels, Views, and Services (e.g., notification service, storage service). This reduced direct dependencies and made responsibilities more explicit.
- **Protocols and Dependency Injection**: Storage and notification services were defined via protocols and injected into view models. This decoupling makes components easier to test and to replace (for example, switching from one storage implementation to another).
- **Reusable Components**: Common UI elements, such as task row views, priority indicators, and statistics cards, were extracted into reusable SwiftUI components. This improved consistency and reduced code duplication.
- **State Management**: `@StateObject` and `@ObservedObject` were used correctly to avoid unnecessary reinitialization of view models. Derived computed properties and private helpers were introduced to keep the public API of view models clean.
- **Scalability in Mind**: The structure now supports adding new modules (such as collaboration features or cloud sync) without needing to rewrite the entire app, making it closer to a production-ready architecture.

---

### 6. Results Achieved

During this internship stage, the TaskFlow application was significantly extended and improved. The main outcomes include:

- Implementation of search and filtering to make working with long lists more convenient.
- Introduction of a simple priority system (Low / Medium / High) and visual indicators in the list UI.
- Full Dark Mode–friendly styling and layout improvements for better readability.
- Alignment of the statistics dashboard with the underlying persistent data and clearer presentation of key metrics.
- Noticeable code clean-up and better separation of concerns within the existing MVVM architecture.

As a result, TaskFlow has evolved from a simple educational MVP into a more realistic and user-friendly productivity application.

---

### 7. Skills Gained

Throughout this practice, several professional skills were strengthened:

- **Advanced Swift and SwiftUI**: Improved understanding of state management, view composition, and integration of system frameworks with SwiftUI.
- **Architectural Thinking (MVVM)**: Gained experience in separating concerns, structuring code for scalability, and introducing service layers and protocols.
- **Notifications and Local Storage**: Learned to work with iOS notifications, manage permissions, schedule and cancel reminders, and persist data using local storage mechanisms.
- **Performance and Optimization**: Developed the ability to identify performance bottlenecks and refactor code and UI to keep the application responsive as complexity grows.
- **Version Control and Collaboration**: Practiced using Git and GitHub for managing changes, maintaining a clean commit history, and treating the project as a real-world codebase.

---

### 8. Project Repository

The full source code of the TaskFlow application, including all features and improvements described in this report, is available on GitHub:

`https://github.com/nurgazy008/taskflow`

The repository tracks the evolution of the project from the initial MVP to the more advanced version developed during this internship stage.

---

### 9. Conclusion

During this internship practice at Bank CenterCredit, the TaskFlow iOS application was successfully advanced from a basic MVP into a more capable and realistic task management tool. New features such as search, priority levels, Dark Mode–aware UI, and refined statistics have brought the application closer to a production-level product, while architectural and code-quality improvements have strengthened its technical foundation.

In future iterations, the project can be extended with features such as reminders and notifications, calendar-based planning, cloud synchronization, multi-device support, collaboration between users, and more advanced analytics. Nonetheless, this stage of development has already provided valuable experience in professional iOS development and laid a solid foundation for further growth of TaskFlow.

