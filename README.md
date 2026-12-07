# ⚙️ TorqueData — Catálogo Técnico de Especificaciones y Repuestos OEM

Aplicación móvil multiplataforma (**Android e iOS**) desarrollada en **Flutter** orientada a mecánicos particulares, talleres automotrices y entusiastas de la mantención vehicular. Permite consultar especificaciones técnicas exactas de fábrica, capacidades de fluidos, torques de apriete y cruce de códigos de repuestos originales (OEM) con sus equivalentes comerciales, operando **sin inicio de sesión** y con **soporte offline**.

---

## 🎯 Propósito del Proyecto

Eliminar los tiempos muertos y errores de compatibilidad en el mesón de repuestos o en el taller al centralizar en una sola consulta rápida:

* **Identificación precisa por motorización:** Filtro en cascada (`Marca → Modelo → Año → Código de Motor`) para evitar confusiones entre versiones diésel y bencineras o cambios de generación.
* **Cruce de códigos OEM y alternativos:** Código original del fabricante junto a sus equivalentes verificados (Mann-Filter, Bosch, Mahle, Sakura, Wix, Denso).
* **Datos críticos de servicio:** Viscosidad y norma de lubricantes (API/ACEA), litros exactos con y sin filtro, torques de apriete (cárter, ruedas, bujías) y notas técnicas de taller.

---

## 🗺️ Hoja de Ruta (Desarrollo Incremental)

* [ ] **Nivel 1 (`v0.1.0`):** Estructura base multiplataforma (Android/iOS), paleta industrial de alto contraste, buscador en cascada y ficha técnica por pestañas con datos locales.
* [ ] **Nivel 2 (`v0.4.0`):** Integración con Firebase Cloud Firestore en modo lectura pública, persistencia offline automática, buscador inverso por código OEM/alternativo y panel de carga rápida protegido por PIN.
* [ ] **Nivel 3 (`v0.7.0`):** Sección local *"Mi Garaje"*, selector de pautas de kilometraje (`10k`, `20k`, `40k`, `60k km`) y exportación directa de listas de repuestos por WhatsApp.
* [ ] **Nivel 4 (`v1.0.0`):** Verificación de actualizaciones OTA vía GitHub Releases, indicador de sincronización de catálogo y liberación comercial oficial.

---

## 🛠️ Stack Tecnológico

* **Framework:** Flutter / Dart (Material 3)
* **Plataformas:** Android (Kotlin) & iOS (Swift)
* **Base de Datos y Caché:** Firebase Cloud Firestore (Lectura pública + persistencia offline nativa)
* **Almacenamiento Local:** SharedPreferences / Hive (Gestión local de *"Mi Garaje"* sin login)

---

## 📂 Estructura del Proyecto

```text
TorqueData/
├── android/                        # Configuración nativa Android (cl.torquedata.torquedata)
├── ios/                            # Configuración nativa iOS (cl.torquedata.torquedata)
├── lib/
│   ├── core/
│   │   └── theme/
│   │       └── app_theme.dart      # Paleta visual de taller (alto contraste)
│   ├── data/
│   │   └── mock_vehiculos.dart     # Catálogo técnico inicial
│   ├── models/
│   │   └── vehiculo_model.dart     # Modelos de Vehículo, Fluidos, Torques y Repuestos OEM
│   ├── screens/
│   │   ├── home_screen.dart        # Buscador en cascada y acceso rápido
│   │   └── ficha_tecnica_screen.dart # Vista detallada por pestañas técnicas
│   └── main.dart
└── pubspec.yaml