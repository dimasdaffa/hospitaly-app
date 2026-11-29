//
//  HelpTopic.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 25/11/26.
//

struct HelpTopic {
    let title: String
    let answer: String

    struct FAQSection {
        let title: String
        let topics: [HelpTopic]
    }

    static let faq = [
        FAQSection(title: "Appointments", topics: [
            HelpTopic(
                title: "How do I book an appointment?",
                answer: "Open Doctors, find a doctor by name or specialty, and choose an available time. Enter your reason for visiting and submit the request."
            ),
            HelpTopic(
                title: "Where can I check my appointment status?",
                answer: "Tap Appointments on Home. Open a visit to see its status and booking reference. Pending Approval means the hospital is still reviewing the request. The bell on Home shows appointment updates."
            ),
            HelpTopic(
                title: "How do I reschedule or cancel an appointment?",
                answer: "Open an eligible future visit in My Appointments. In Appointment Details, tap Reschedule to pick a new time, or choose the cancellation action and submit a reason. The hospital reviews cancellation requests."
            )
        ]),
        FAQSection(title: "Account", topics: [
            HelpTopic(
                title: "How do I create an account?",
                answer: "Tap Sign Up on the Sign In screen. Enter your name, email, and password, then tap Create Account. Tap Sign In when the sign-in form reopens."
            ),
            HelpTopic(
                title: "Can I reset my password?",
                answer: "Email password reset is currently unavailable. If you know your current password and can sign in, you can change it in Profile → Security."
            )
        ]),
        FAQSection(title: "Using Hospitaly", topics: [
            HelpTopic(
                title: "How do I message a doctor?",
                answer: "Open Chat, tap the compose icon, and select a doctor. Only doctors with a linked messaging account appear in New Message."
            ),
            HelpTopic(
                title: "Where can I find my medical records and lab results?",
                answer: "Tap Records on Home. Open a record to view its details. If a lab report includes a PDF, tap Download PDF to save it."
            ),
            HelpTopic(
                title: "How do I upload a document or BPJS card?",
                answer: "Open Documents on Home and tap Upload New Document. Choose a PDF, JPEG, or PNG up to 5 MiB, add a name and category, and tap Submit Document."
            ),
            HelpTopic(
                title: "How do I log a health reading?",
                answer: "Open Health Tracker from Home and tap the plus button. Choose Blood Pressure, Weight, or Heart Rate, enter your reading, and tap Save Entry."
            ),
            HelpTopic(
                title: "How do I record a dose I’ve taken?",
                answer: "On Home, find the dose in Today’s Care Plan and tap Mark as Taken."
            )
        ])
    ]
}
