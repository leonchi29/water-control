import SwiftUI

struct ContentView: View {
    // Obtenemos una instancia del NotificationManager
    @StateObject private var notificationManager = NotificationManager.shared
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "drop.fill")
                .font(.system(size: 80))
                .foregroundStyle(.blue)
            
            Text("WaterControl")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Recordatorios para mantenerse hidratado.")
                .font(.subheadline)
                .foregroundStyle(.gray)
            
            // Botón para solicitar permisos
            Button("1. Activar Permisos de Notificación") {
                Task {
                    await notificationManager.requestNotificationPermission()
                }
            }
            .padding()
            .background(notificationManager.isPermissionGranted ? Color.green : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(notificationManager.isPermissionGranted) // Se deshabilita si ya tiene permiso
            
            // Botón para programar las alertas
            Button("2. Iniciar Recordatorios Críticos") {
                notificationManager.scheduleCriticalAlert()
            }
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(!notificationManager.isPermissionGranted) // Se habilita solo si hay permiso
            
            // Botón para detener las alertas
            Button("Detener Todos los Recordatorios") {
                notificationManager.cancelNotifications()
            }
            .padding()
            .background(Color.red)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
        .onAppear {
            // Comprobar el estado del permiso al abrir la app
            Task {
                await notificationManager.requestNotificationPermission()
            }
        }
    }
}

#Preview {
    ContentView()
}
