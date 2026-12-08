# 🪚 Public Safety DevOps: Guía de Arquitectura y CI/CD con Temática Chainsaw Man
 
> **Stack Tecnológico:** C# (.NET) • NUnit • Jenkins • Docker • Servidor Propio (Linux)  
> **Nivel de Spoilers:** Ninguno (basado exclusivamente en la Temporada 1 del anime y la película de Reze).
 
---
 
## 1. Arquitectura de Contenedores Docker («División Especial 4»)
 
En lugar de utilizar nombres genéricos (`api`, `db`, `proxy`), cada servicio de tu red Docker representará a un personaje de Seguridad Pública o demonio según su función técnica en el sistema.
 
| Contenedor / Servicio | Personaje | Rol Técnico en el Ecosistema | Tecnología Sugerida |
| :--- | :--- | :--- | :--- |
| `pochita-core` | **Pochita** | **Motor CI/CD:** Agente/nodo de Jenkins que ejecuta los *builds* y arranca todo el ciclo al «tirar de la anilla». | Jenkins Agent / Docker-in-Docker |
| `denji-api` | **Denji** | **API Principal:** Aplicación backend en C#. Necesita «sangre» (datos y peticiones) para operar y responder eventos. | C# / ASP.NET Core Web API |
| `power-db` | **Power** | **Base de Datos:** Almacena toda la «sangre» (datos persistentes, registros de contratos y estados) que alimenta a `denji-api`. | PostgreSQL / SQL Server / Redis |
| `makima-proxy` | **Makima** | **Reverse Proxy / Gateway:** Controla todo el tráfico entrante, enruta peticiones hacia cada contenedor y aplica reglas de seguridad. | Nginx / Traefik |
| `aki-scheduler` | **Aki** | **Worker de Tareas:** Servicio en segundo plano que ejecuta *cron jobs*, limpia logs antiguos y vigila el estado del sistema («Demonio del Futuro»). | C# Worker Service (.NET) |
| `reze-chaos` | **Reze** | **Pruebas de Estrés / Caos:** Contenedor efímero que lanza ráfagas masivas de peticiones («explosiones») para validar la resistencia antes de producción. | k6 / Apache JMeter / Script C# |
 
---
 
## 2. Esquema de la Red Docker (`public-safety-net`)
 
```text
                        [ Tráfico Externo / Usuario ]
                                      │
                                      ▼
                        ┌───────────────────────────┐
                        │       makima-proxy        │
                        │    (Control & Enrutado)   │
                        └─────────────┬─────────────┘
                                      │
                 ┌────────────────────┼────────────────────┐
                 ▼                    ▼                    ▼
   ┌───────────────────────┐ ┌─────────────────┐ ┌───────────────────────┐
   │       denji-api       │ │  aki-scheduler  │ │      reze-chaos       │
   │  (Lógica C# / .NET)   │ │  (Cron & Logs)  │ │ (Tests de Carga/Caos) │
   └───────────┬───────────┘ └────────┬────────┘ └───────────────────────┘
               │                      │
               └──────────┬───────────┘
                          ▼
            ┌───────────────────────────┐
            │         power-db          │
            │  (Base de Datos / Sangre) │
            └───────────────────────────┘
```
 
---
 
## 3. Pipeline Declarativo en Jenkins (`Jenkinsfile`)
 
Cada etapa (`stage`) del pipeline simula una fase de entrenamiento o misión de los cazadores de demonios. Si alguna prueba falla, el pipeline aborta el despliegue automáticamente.
 
### Fases del Pipeline
 
1. **Tirar de la anilla (`Checkout & Restore`):** Descarga el código fuente desde Git y restaura los paquetes NuGet (`dotnet restore`).
2. **Entrenamiento con Kishibe (`Build & NUnit Tests`):** Compila la solución (`dotnet build`) y ejecuta la suite de **NUnit** (`dotnet test`). Si un solo test falla, Kishibe detiene la misión.
3. **Contrato Demoníaco (`Docker Build`):** Construye las imágenes Docker de los servicios y las etiqueta con el número de compilación (`BUILD_NUMBER`).
4. **Caza de Demonios (`Integration & Reze Stress Test`):** Levanta un entorno aislado, ejecuta pruebas de integración/carga con `reze-chaos` y limpia los contenedores temporales.
5. **Despliegue en Seguridad Pública (`Deploy to Server`):** Despliega las nuevas imágenes en tu servidor propio mediante SSH o contexto remoto de Docker.
 
---
 
## 4. Hoja de Ruta de Ejercicios Prácticos (C# y NUnit)
 
Para practicar arquitectura limpia, inyección de dependencias y pruebas unitarias con **NUnit**, desarrolla un microproyecto llamado **Public Safety Contract Manager** (Gestor de Contratos con Demonios).
 
### Módulo 1: Dominio y Reglas de Negocio (C#)
Crea entidades y servicios con lógica real para testear:
* **`DevilHunter` (Cazador):** Propiedades como `Name`, `BloodLevel` (0 a 100), `RemainingLifespanYears`, `HasChainsawHeart`.
* **`DevilContract` (Contrato):** Relaciona un cazador con un demonio (`FoxDevil`, `FutureDevil`, `ChainsawDevil`) y define el coste del contrato.
* **Reglas de negocio:**
  * Denji no puede activar su motosierra si `BloodLevel <= 10`.
  * Aki no puede invocar al Demonio Zorro si no tiene suficiente energía/tributo disponible.
  * Power rechaza cualquier recurso etiquetado como `"Vegetable"` lanzando una excepción personalizada `PowerRefusesVegetablesException`.
 
### Módulo 2: Suite de Pruebas en NUnit
Implementa casos de prueba cubriendo distintos atributos de NUnit (`[Test]`, `[TestCase]`, `[SetUp]`):
 
```csharp
using NUnit.Framework;
 
namespace PublicSafety.Tests
{
    [TestFixture]
    public class DenjiTransformationTests
    {
        private DevilHunter _denji;
 
        [SetUp]
        public void Setup()
        {
            _denji = new DevilHunter
            {
                Name = "Denji",
                HasChainsawHeart = true,
                BloodLevel = 50
            };
        }
 
        [Test]
        public void PullCord_WithEnoughBlood_ActivatesChainsawMode()
        {
            var result = _denji.PullCord();
 
            Assert.That(result, Is.True);
            Assert.That(_denji.IsTransformed, Is.True);
        }
 
        [TestCase(0)]
        [TestCase(5)]
        [TestCase(10)]
        public void PullCord_WithLowBlood_ThrowsInsufficientBloodException(int lowBlood)
        {
            _denji.BloodLevel = lowBlood;
 
            Assert.Throws<InsufficientBloodException>(() => _denji.PullCord());
        }
    }
}
```
 
### Módulo 3: Mocks e Integración
* **Mocking (`Moq` o `NSubstitute`):** Simula el repositorio de `power-db` para probar la lógica de `denji-api` sin levantar una base de datos real durante la fase de pruebas unitarias.
* **Health Checks:** Añade un endpoint `/health` en `denji-api` que verifique la conexión con `power-db` («¿Hay sangre disponible?») para que `makima-proxy` y Jenkins sepan si el contenedor está sano.
 
---
 
## 5. Checklist de Progreso Offline
 
- [ ] **Paso 1:** Crear solución `.NET` (`PublicSafety.sln`) con proyecto API (`DenjiApi`) y proyecto de tests (`PublicSafety.Tests`).
- [ ] **Paso 2:** Escribir las primeras 5 pruebas unitarias en **NUnit** y ejecutar `dotnet test` localmente.
- [ ] **Paso 3:** Crear el `Dockerfile` para `denji-api` y levantar la red básica con `docker-compose.yml` (`denji-api` + `power-db`).
- [ ] **Paso 4:** Configurar el repositorio en **Jenkins** y ejecutar las fases 1 a 3 del `Jenkinsfile`.
- [ ] **Paso 5:** Añadir `makima-proxy` (Nginx) y automatizar el despliegue en tu servidor propio.
 