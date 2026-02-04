import AVFoundation
import Vision
import UIKit

// NOTA: Este es un placeholder. La lógica real de detección de "beber agua"
// requeriría un modelo de Core ML entrenado.

protocol CameraVisionManagerDelegate: AnyObject {
    func didDetectDrinkingAction()
    func cameraSetupFailed()
}

class CameraVisionManager: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    
    weak var delegate: CameraVisionManagerDelegate?
    
    private let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.watercontrol.sessionQueue")
    
    // Placeholder para el modelo de IA
    // var drinkingDetectionModel: VNCoreMLModel?
    
    override init() {
        super.init()
        // Cargar el modelo de Core ML
        // guard let model = try? VNCoreMLModel(for: YourDrinkingDetector().model) else {
        //     print("Error al cargar el modelo de Core ML")
        //     return
        // }
        // self.drinkingDetectionModel = model
    }
    
    func setupCamera() {
        sessionQueue.async { [weak self] in
            self?._setupCamera()
        }
    }
    
    private func _setupCamera() {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            delegate?.cameraSetupFailed()
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
            
            videoOutput.setSampleBufferDelegate(self, queue: sessionQueue)
            if captureSession.canAddOutput(videoOutput) {
                captureSession.addOutput(videoOutput)
            }
            
            captureSession.startRunning()
            print("Sesión de cámara iniciada.")
            
        } catch {
            print("Error al configurar la cámara: \(error)")
            delegate?.cameraSetupFailed()
        }
    }
    
    func stopCamera() {
        sessionQueue.async { [weak self] in
            self?.captureSession.stopRunning()
            print("Sesión de cámara detenida.")
        }
    }
    
    // Función que se llama por cada frame de la cámara
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Aquí es donde procesaríamos el frame con el modelo de Vision y Core ML
        
        // 1. Crear un request con el modelo
        // guard let model = drinkingDetectionModel else { return }
        // let request = VNCoreMLRequest(model: model) { [weak self] request, error in
        //     self?.handleDetectionResults(request.results)
        // }
        
        // 2. Ejecutar el request en el frame
        // guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        // try? VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:]).perform([request])
        
        // --- SIMULACIÓN ---
        // Para fines de demostración, simularemos una detección después de 5 segundos.
        // En un caso real, la detección sería en tiempo real.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            // self.delegate?.didDetectDrinkingAction()
        }
    }
    
    private func handleDetectionResults(_ results: [Any]?) {
        guard let observations = results as? [VNClassificationObservation] else { return }
        
        // Si el modelo clasifica la acción como "bebiendo" con alta confianza
        if let bestResult = observations.first(where: { $0.confidence > 0.9 }), bestResult.identifier == "is_drinking" {
            DispatchQueue.main.async {
                self.delegate?.didDetectDrinkingAction()
            }
        }
    }
}
