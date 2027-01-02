//
//  HospitalyApp.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 22/11/26.
//

import Foundation
import SwiftUI

@main
struct HospitalyApp: App {
    @State private var launch: Result<
        (
            session: SessionStore, doctorService: DoctorService,
            appointmentService: AppointmentService, notificationService: NotificationService,
            carePlanService: CarePlanService, healthService: HealthService,
            medicalRecordsService: MedicalRecordsService, messageService: MessageService,
            assistantService: AssistantService,
            documentService: DocumentService
        ),
        Error
    > = Result {
        let baseURL = try AppConfig.apiBaseURL()
        let client = APIClient(baseURL: baseURL)
        let session = SessionStore(
            authService: AuthService(client: client),
            profileService: ProfileService(client: client),
            tokenStore: TokenStore(account: baseURL.absoluteString)
        )
        return (
            session, DoctorService(client: client), AppointmentService(client: client),
            NotificationService(client: client), CarePlanService(client: client), HealthService(client: client),
            MedicalRecordsService(client: client), MessageService(client: client),
            AssistantService(client: client), DocumentService(client: client)
        )
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch launch {
                case .success(let dependencies):
                    RootView(
                        session: dependencies.session,
                        doctorService: dependencies.doctorService,
                        appointmentService: dependencies.appointmentService,
                        notificationService: dependencies.notificationService,
                        carePlanService: dependencies.carePlanService,
                        healthService: dependencies.healthService,
                        medicalRecordsService: dependencies.medicalRecordsService,
                        messageService: dependencies.messageService,
                        assistantService: dependencies.assistantService,
                        documentService: dependencies.documentService
                    )
                case .failure(let error):
                    ContentUnavailableView(
                        "Hospitaly Couldn’t Start",
                        systemImage: "network.slash",
                        description: Text(error.patientMessage("Close Hospitaly and reopen it to try again."))
                    )
                }
            }
            .preferredColorScheme(.light)
        }
    }
}
