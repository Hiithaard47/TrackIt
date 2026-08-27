# TrackEat! 🍲

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=flat&logo=dart&logoColor=white)](https://dart.dev/)
[![Hive](https://img.shields.io/badge/Hive-NoSQL-orange.svg)](https://pub.dev/packages/hive)

**TrackEat!** is an offline-first mobile business utility designed to streamline order fulfillment, catalog management, and customer invoicing for homemade food ventures and small kitchens handling high daily order volumes.

## 🚀 The Problem It Solves

Small food businesses often manage dozens of daily orders across messaging apps and handwritten notes. When handling 100+ menu items with varying units (pcs, gms, ml) and specific pickup times, tracking orders and calculating bills manually becomes tedious and prone to errors. 

TrackEat! solves this by providing a lightning-fast, offline-first mobile workflow tailored specifically for rapid order building and instant WhatsApp invoicing.

## ✨ Core Features

* **⚡ Offline-First Architecture:** Powered by Hive NoSQL for instant local data persistence without network latency. 
* **🔍 Dynamic Search & Smart Cart:** Real-time filtering across 100+ catalog items. Features a custom "floating cart" mechanism where selected items smoothly pin to the top of the queue upon focus change.
* **📏 Multi-Unit Computation:** Flexible native pricing logic supporting diverse unit types (`pcs`, `gms`, `ml`) with dynamic proportional cost calculations.
* **📋 One-Tap WhatsApp Billing:** Instant invoice generation formatted directly for clipboard export, eliminating manual bill typing.
* **📦 Bulk Menu Import:** Built-in string parser supporting batch imports of entire menu catalogs using structured text syntax (e.g., `Dish Name | Qty | Unit | Price`), featuring duplicate detection and error handling.
* **📱 Adaptive Viewport Layout:** Engineered with bounded layout constraints and flexible sizing to prevent UI hazard clipping across diverse mobile screen aspect ratios.

## 🛠️ Tech Stack & Architecture

* **Framework:** Flutter
* **Language:** Dart
* **Local Storage / Database:** Hive (NoSQL)
* **Architecture:** Service-oriented architecture separating UI screens, custom reusable widgets, data models, and database access logic.

* ## 📱 App Gallery

### Order Management & Lifecycle
| Live Order Creation (GIF) | Order Actions (Edit / Cancel) | Order Completion & History (GIF) |
| :---: | :---: | :---: |
| <img src="./App%20Images%20and%20GIFs/David%20Order.gif" width="180" alt="Order Creation" /> | <img src="./App%20Images%20and%20GIFs/Edit%20Cancel%20Order.jpg" width="180" alt="Edit Cancel Order" /> | <img src="./App%20Images%20and%20GIFs/Done%20History.gif" width="180" alt="Order Completion" /> |

### Menu Catalog & Dish Configuration
| Menu Overview | Add New Dish | Edit Existing Dish | Bulk AI Import (GIF) |
| :---: | :---: | :---: | :---: |
| <img src="./App%20Images%20and%20GIFs/Menu.jpg" width="180" alt="Menu Screen" /> | <img src="./App%20Images%20and%20GIFs/Add%20New%20Dish.jpg" width="180" alt="Add Dish" /> | <img src="./App%20Images%20and%20GIFs/Edit%20Dish.jpg" width="180" alt="Edit Dish" /> | <img src="./App%20Images%20and%20GIFs/Bulk%20Import.gif" width="180" alt="Bulk Import" /> |
