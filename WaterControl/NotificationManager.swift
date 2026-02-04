import UserNotifications

@MainActor
class NotificationManager: ObservableObject {
    
    static let shared = NotificationManager()
    
    @Published var isPermissionGranted = false
    
    private init() {}
    
    /// Solicita al usuario permiso para enviar notificaciones, incluyendo alertas críticas.
    /// NOTA: Las alertas críticas requieren un permiso especial (entitlement) de Apple.
    /// La app debe tener esa capacidad añadida en Xcode para que esto funcione.
    func requestNotificationPermission() async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge, .criticalAlert])
            self.isPermissionGranted = granted
            
            if granted {
                print("Permiso para notificaciones críticas concedido.")
            } else {
                print("Permiso para notificaciones (incluyendo críticas) fue denegado.")
            }
        } catch {
            print("Error al solicitar permisos de notificación: \(error)")
            self.isPermissionGranted = false
        }
    }
    
    /// Programa una alerta crítica recurrente.
    /// Esta notificación sonará incluso si el dispositivo está en modo silencioso o "No Molestar".
    func scheduleCriticalAlert() {
        guard isPermissionGranted else {
            print("No se puede programar la alerta: el permiso no ha sido concedido.")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "¡Es hora de hidratarse! 💧"
        content.body = "Mamá, un recordatorio para que bebas un vaso de agua. ¡Es importante!"
        
        // Clave: Define el sonido como crítico.
        // Asegúrate de tener un archivo de sonido (ej: "alarm.wav") en tu proyecto en Xcode.
        // Si no se encuentra el archivo, usará el sonido crítico por defecto.
        content.sound = .criticalSoundNamed(UNNotificationSoundName("alarm.wav"), withAudioVolume: 1.0)

        // Configura el disparador: en este caso, se repetirá cada hora (3600 segundos).
        // Para pruebas, puedes usar un valor más bajo como 60 segundos.
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: true)
        
        // Crea y añade la solicitud de notificación.
        let request = UNNotificationRequest(identifier: "water_reminder_critical", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error al programar la alerta crítica: \(error)")
            } else {
                print("¡Alerta crítica programada con éxito! Se repetirá cada hora.")
            }
        }
    }
    
    /// Cancela todas las notificaciones pendientes.
    func cancelNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("Todas las notificaciones pendientes han sido canceladas.")
    }
}
