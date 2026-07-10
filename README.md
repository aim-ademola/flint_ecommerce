# 🛍️ Flint Commerce Starter

The official starter template for building modern, production-ready e-commerce applications with the **Flint ecosystem**.

Flint Commerce Starter demonstrates how **Flint Dart** and **Flint UI** work together to deliver a complete full-stack commerce solution with a customer storefront, powerful admin dashboard, and scalable backend API.

---

## 🚀 Features

### Customer Storefront

* Browse products
* Product catalog
* Shopping experience
* Authentication
* Order management
* Responsive web interface

### Admin Dashboard

* Dashboard overview
* Product management
* Order management
* Customer management
* Authentication
* Commerce analytics
* Administrative workflows

---

## ⚙️ Tech Stack

### Backend

* **Flint Dart**
* REST API
* Routing
* Middleware
* Authentication
* ORM
* Validation

### Frontend

* **Flint UI**
* Component-based architecture
* Reactive UI
* Resource-driven pages
* Modern design system

### Mobile

* Flutter-ready API contract for customer applications

---

## 📁 Project Structure

```text
lib/
├── api/
├── config/
├── controllers/
├── models/
├── routes/
├── services/
├── ui/
│   ├── components/
│   ├── controllers/
│   ├── pages/
│   └── resources/
└── main.dart
```

---

## 🌐 Application Routes

| Route                   | Description             |
| ----------------------- | ----------------------- |
| `/`                     | Storefront Home         |
| `/store`                | Product Catalog         |
| `/admin`                | Commerce Administration |
| `/login`                | Operator Login          |
| `/register`             | Operator Registration   |
| `/api/catalog/products` | Product Catalog API     |
| `/api/orders`           | Order API               |
| `/api/admin/dashboard`  | Dashboard API           |

---

## 🏗 UI Architecture

The browser entry point is intentionally minimal.

```dart
void main() {
  const FlintCommerceAppController().boot();
}
```

Application bootstrapping is handled by:

```text
lib/ui/controllers/flint_commerce_app_controller.dart
```

The controller is responsible for:

* Application bootstrapping
* Route registration
* Page rendering
* Resource management
* Theme initialization
* Design system integration

---

## 🎨 Flint UI Components

This starter uses the latest Flint UI architecture, including:

* StatelessComponent
* StatefulComponent
* View build()
* PageRegistry
* ResourceController
* ResourceView
* DartStyle

Along with a rich collection of reusable UI components:

* Forms
* Tables
* Buttons
* Links
* Badges
* Cards
* Navigation
* Layouts
* Commerce components

---

## 💻 Development

### Install dependencies

```bash
dart pub get
```

### Analyze the project

```bash
dart analyze lib
```

### Build the Flint UI web bundle

```bash
dart run flint_dart:flint_dart web --build-only
```

### Start the application

```bash
dart lib/main.dart
```

---

## 🌱 Database Seeders

Seeder registry:

```text
lib/config/seeder_registry.dart
```

Run seeders:

```bash
flint --db-seed
```

---

## 🔐 Demo Account

```text
Email:
demo@flintdart.dev

Password:
password
```

---

## 🎯 Purpose

Flint Commerce Starter is designed to help developers quickly bootstrap a production-quality commerce platform using the Flint ecosystem.

Whether you're building an online store, marketplace, SaaS platform, or enterprise commerce solution, this project provides a strong foundation that can be customized to your needs.

---

## 🤝 Contributing

Contributions, feature requests, and bug reports are welcome.

If you find an issue or have an idea for improvement, feel free to open an issue or submit a pull request.

---

## 📚 Learn More

* Flint Dart — Backend framework for Dart developers.
* Flint UI — Modern interactive web UI framework.
* Flutter — Mobile applications powered by the same backend APIs.

---

Built with ❤️ using **Flint Dart** and **Flint UI**.
