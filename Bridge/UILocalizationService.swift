//
//  UILocalizationService.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/5/25.
//

import Foundation

struct UILocalizationService {
    static func localizedString(_ key: String, language: String) -> String {
        // If English or unsupported language, return the key (English)
        guard language != "en" else {
            return englishStrings[key] ?? key
        }
        
        switch language {
        case "es":
            return spanishStrings[key] ?? englishStrings[key] ?? key
        case "vi":
            return vietnameseStrings[key] ?? englishStrings[key] ?? key
        default:
            return englishStrings[key] ?? key
        }
    }
    
    // MARK: - English Strings
    private static let englishStrings: [String: String] = [
        // Navigation & App
        "app_name": "Bridge",
        "settings": "Settings",
        "log_out": "Log Out",
        "close": "Close",
        "save": "Save",
        "cancel": "Cancel",
        "send": "Send",
        "ok": "OK",
        "error": "Error",
        "success": "Success",
        
        // ParentHomeView
        "hi_greeting": "Hi, %@",
        "school_updates": "Here's what's happening at school.",
        "notify_school": "Notify the School",
        "early_pickup_button": "My child will be\npicked up early",
        "absence_button": "My child will\nbe absent",
        "messages": "Messages",
        "no_messages": "No messages yet.",
        
        // ParentMessageDetailView
        "read_aloud": "Read Aloud",
        "stop_reading": "Stop Reading",
        "simplify": "Simplify",
        "simplifying": "Simplifying…",
        "translating": "Translating…",
        "simplified": "Simplified:",
        "quick_reply": "Quick Reply",
        "got_it": "Got it",
        "have_question": "I have a question",
        "please_call": "Please call me",
        "message": "Message",
        
        // EarlyPickupView
        "early_pickup": "Early Pickup",
        "pickup_question": "When will your child be picked up?",
        "pickup_date_time": "Pickup Date & Time",
        "additional_note": "Additional Note (Optional)",
        "user_id_missing": "User ID is missing",
        "request_failed": "Failed to send request. Please try again.",
        
        // AbsenceView
        "report_absence": "Report Absence",
        "absence_question": "When will your child be absent?",
        "absence_date": "Absence Date",
        
        // ParentSettingsView
        "account": "Account",
        "preferred_language": "Preferred Language",
        "language": "Language",
        "english": "English",
        "spanish": "Spanish",
        "vietnamese": "Vietnamese",
        "settings_saved": "Settings saved successfully.",
        "save_failed": "Failed to save settings. Please try again.",
        "unable_to_save": "Unable to save settings. Please try again.",
        
        // Alerts & Errors
        "quick_reply_sent": "Quick reply sent!",
        "response_sent": "Response sent: %@",
        "reply_failed": "Failed to send quick reply. Please try again.",
        "response_failed": "Failed to send response. Please try again.",
        "missing_info": "Missing required information",
        "translation_failed": "Translation failed. Please try again.",
        "yes": "YES",
        "no": "NO",
    ]
    
    // MARK: - Spanish Strings
    private static let spanishStrings: [String: String] = [
        // Navigation & App
        "app_name": "Bridge",
        "settings": "Configuración",
        "log_out": "Cerrar Sesión",
        "close": "Cerrar",
        "save": "Guardar",
        "cancel": "Cancelar",
        "send": "Enviar",
        "ok": "OK",
        "error": "Error",
        "success": "Éxito",
        
        // ParentHomeView
        "hi_greeting": "Hola, %@",
        "school_updates": "Esto es lo que está pasando en la escuela.",
        "notify_school": "Notificar a la Escuela",
        "early_pickup_button": "Mi hijo será\nrecogido temprano",
        "absence_button": "Mi hijo\nestaremos ausentes",
        "messages": "Mensajes",
        "no_messages": "Aún no hay mensajes.",
        
        // ParentMessageDetailView
        "read_aloud": "Leer en Voz Alta",
        "stop_reading": "Dejar de Leer",
        "simplify": "Simplificar",
        "simplifying": "Simplificando…",
        "translating": "Traduciendo…",
        "simplified": "Simplificado:",
        "quick_reply": "Respuesta Rápida",
        "got_it": "Entendido",
        "have_question": "Tengo una pregunta",
        "please_call": "Por favor llámame",
        "message": "Mensaje",
        
        // EarlyPickupView
        "early_pickup": "Recogida Temprana",
        "pickup_question": "¿Cuándo será recogido su hijo?",
        "pickup_date_time": "Fecha y Hora de Recogida",
        "additional_note": "Nota Adicional (Opcional)",
        "user_id_missing": "Falta el ID de usuario",
        "request_failed": "No se pudo enviar la solicitud. Por favor, inténtelo de nuevo.",
        
        // AbsenceView
        "report_absence": "Reportar Ausencia",
        "absence_question": "¿Cuándo estará ausente su hijo?",
        "absence_date": "Fecha de Ausencia",
        
        // ParentSettingsView
        "account": "Cuenta",
        "preferred_language": "Idioma Preferido",
        "language": "Idioma",
        "english": "Inglés",
        "spanish": "Español",
        "vietnamese": "Vietnamita",
        "settings_saved": "Configuración guardada exitosamente.",
        "save_failed": "No se pudieron guardar la configuración. Por favor, inténtelo de nuevo.",
        "unable_to_save": "No se pudo guardar la configuración. Por favor, inténtelo de nuevo.",
        
        // Alerts & Errors
        "quick_reply_sent": "¡Respuesta rápida enviada!",
        "response_sent": "Respuesta enviada: %@",
        "reply_failed": "No se pudo enviar la respuesta rápida. Por favor, inténtelo de nuevo.",
        "response_failed": "No se pudo enviar la respuesta. Por favor, inténtelo de nuevo.",
        "missing_info": "Falta información requerida",
        "translation_failed": "La traducción falló. Por favor, inténtelo de nuevo.",
        "yes": "SÍ",
        "no": "NO",
    ]
    
    // MARK: - Vietnamese Strings
    private static let vietnameseStrings: [String: String] = [
        // Navigation & App
        "app_name": "Bridge",
        "settings": "Cài Đặt",
        "log_out": "Đăng Xuất",
        "close": "Đóng",
        "save": "Lưu",
        "cancel": "Hủy",
        "send": "Gửi",
        "ok": "OK",
        "error": "Lỗi",
        "success": "Thành Công",
        
        // ParentHomeView
        "hi_greeting": "Xin chào, %@",
        "school_updates": "Đây là những gì đang xảy ra ở trường.",
        "notify_school": "Thông Báo Cho Trường",
        "early_pickup_button": "Con tôi sẽ được\nđón sớm",
        "absence_button": "Con tôi sẽ\nvắng mặt",
        "messages": "Tin Nhắn",
        "no_messages": "Chưa có tin nhắn nào.",
        
        // ParentMessageDetailView
        "read_aloud": "Đọc To",
        "stop_reading": "Dừng Đọc",
        "simplify": "Đơn Giản Hóa",
        "simplifying": "Đang đơn giản hóa…",
        "translating": "Đang dịch…",
        "simplified": "Đã Đơn Giản Hóa:",
        "quick_reply": "Trả Lời Nhanh",
        "got_it": "Đã Hiểu",
        "have_question": "Tôi có một câu hỏi",
        "please_call": "Xin vui lòng gọi cho tôi",
        "message": "Tin Nhắn",
        
        // EarlyPickupView
        "early_pickup": "Đón Sớm",
        "pickup_question": "Khi nào con bạn sẽ được đón?",
        "pickup_date_time": "Ngày và Giờ Đón",
        "additional_note": "Ghi Chú Thêm (Tùy Chọn)",
        "user_id_missing": "Thiếu ID người dùng",
        "request_failed": "Không thể gửi yêu cầu. Vui lòng thử lại.",
        
        // AbsenceView
        "report_absence": "Báo Cáo Vắng Mặt",
        "absence_question": "Khi nào con bạn sẽ vắng mặt?",
        "absence_date": "Ngày Vắng Mặt",
        
        // ParentSettingsView
        "account": "Tài Khoản",
        "preferred_language": "Ngôn Ngữ Ưa Thích",
        "language": "Ngôn Ngữ",
        "english": "Tiếng Anh",
        "spanish": "Tiếng Tây Ban Nha",
        "vietnamese": "Tiếng Việt",
        "settings_saved": "Đã lưu cài đặt thành công.",
        "save_failed": "Không thể lưu cài đặt. Vui lòng thử lại.",
        "unable_to_save": "Không thể lưu cài đặt. Vui lòng thử lại.",
        
        // Alerts & Errors
        "quick_reply_sent": "Đã gửi trả lời nhanh!",
        "response_sent": "Đã gửi phản hồi: %@",
        "reply_failed": "Không thể gửi trả lời nhanh. Vui lòng thử lại.",
        "response_failed": "Không thể gửi phản hồi. Vui lòng thử lại.",
        "missing_info": "Thiếu thông tin cần thiết",
        "translation_failed": "Dịch không thành công. Vui lòng thử lại.",
        "yes": "CÓ",
        "no": "KHÔNG",
    ]
}

