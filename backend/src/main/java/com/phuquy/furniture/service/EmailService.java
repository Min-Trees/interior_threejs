package com.phuquy.furniture.service;

import com.phuquy.furniture.entity.Order;
import jakarta.mail.internet.MimeMessage;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.text.DecimalFormat;

@Service
@Slf4j
public class EmailService {

    @Autowired(required = false)
    private JavaMailSender mailSender;

    @Value("${spring.mail.username:}")
    private String mailUsername;

    private boolean isMailConfigured() {
        return mailSender != null && mailUsername != null && !mailUsername.isBlank();
    }

    @Async
    public void sendOrderConfirmation(String toEmail, Order order) {
        if (toEmail == null || toEmail.isBlank() || order == null) return;

        DecimalFormat df = new DecimalFormat("#,###");
        String subject = "[Nội Thất Phú Quý] Xác nhận đơn hàng #" + order.getOrderCode();
        String htmlContent = """
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e7e5e4; border-radius: 16px; overflow: hidden;">
                  <div style="background: #1c1917; color: #fbbf24; padding: 24px; text-align: center;">
                    <h2 style="margin: 0; font-family: Georgia, serif;">NỘI THẤT CAO CẤP PHÚ QUÝ</h2>
                    <p style="margin: 6px 0 0; color: #d6d3d1; font-size: 13px;">Xác nhận đơn hàng thành công</p>
                  </div>
                  <div style="padding: 24px; color: #292524; font-size: 14px; line-height: 1.6;">
                    <p>Xin chào <strong>%s</strong>,</p>
                    <p>Cảm ơn Quý khách đã đặt hàng tại Showroom Phú Quý. Thông tin đơn hàng của Quý khách như sau:</p>
                    <div style="background: #fafaf9; padding: 16px; border-radius: 12px; border: 1px solid #e7e5e4; margin: 16px 0;">
                      <p style="margin: 4px 0;"><strong>Mã đơn hàng:</strong> %s</p>
                      <p style="margin: 4px 0;"><strong>Tổng thanh toán:</strong> %s VNĐ</p>
                      <p style="margin: 4px 0;"><strong>Phương thức:</strong> %s</p>
                      <p style="margin: 4px 0;"><strong>Địa chỉ giao:</strong> %s</p>
                    </div>
                    <p>Đội ngũ chăm sóc khách hàng sẽ liên hệ xác nhận lịch giao hàng & lắp đặt miễn phí tận nhà trong thời gian sớm nhất.</p>
                  </div>
                  <div style="background: #f5f5f4; padding: 16px; text-align: center; font-size: 12px; color: #78716c;">
                    Showroom Phú Quý • Hotline: 1900 6868 • Bảo hành chính hãng 3 năm
                  </div>
                </div>
                """.formatted(
                order.getRecipientName(),
                order.getOrderCode(),
                df.format(order.getTotalAmount()),
                order.getPaymentMethod().name(),
                order.getShippingAddress()
        );

        dispatchHtmlEmail(toEmail, subject, htmlContent, "Order Confirmation #" + order.getOrderCode());
    }

    @Async
    public void sendOrderStatusUpdate(String toEmail, Order order) {
        if (toEmail == null || toEmail.isBlank() || order == null) return;

        String subject = "[Nội Thất Phú Quý] Cập nhật trạng thái đơn hàng #" + order.getOrderCode();
        String htmlContent = """
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e7e5e4; border-radius: 16px; overflow: hidden;">
                  <div style="background: #1c1917; color: #fbbf24; padding: 20px; text-align: center;">
                    <h3 style="margin: 0; font-family: Georgia, serif;">CẬP NHẬT ĐƠN HÀNG #%s</h3>
                  </div>
                  <div style="padding: 24px; color: #292524; font-size: 14px; line-height: 1.6;">
                    <p>Xin chào <strong>%s</strong>,</p>
                    <p>Đơn hàng <strong>#%s</strong> của Quý khách đã được cập nhật trạng thái:</p>
                    <p style="font-size: 16px; font-weight: bold; color: #b45309;">Trạng thái xử lý: %s | Thanh toán: %s</p>
                    <p>Quý khách có thể theo dõi chi tiết tại mục Lịch sử đơn hàng trên website Phú Quý.</p>
                  </div>
                </div>
                """.formatted(
                order.getOrderCode(),
                order.getRecipientName(),
                order.getOrderCode(),
                order.getStatus().name(),
                order.getPaymentStatus().name()
        );

        dispatchHtmlEmail(toEmail, subject, htmlContent, "Order Status Update #" + order.getOrderCode());
    }

    @Async
    public void sendPasswordResetOtp(String toEmail, String fullName, String otpCode) {
        if (toEmail == null || toEmail.isBlank()) return;

        String subject = "[Nội Thất Phú Quý] Mã xác thực OTP đặt lại mật khẩu";
        String htmlContent = """
                <div style="font-family: Arial, sans-serif; max-width: 520px; margin: 0 auto; border: 1px solid #e7e5e4; border-radius: 16px; overflow: hidden;">
                  <div style="background: #1c1917; color: #fbbf24; padding: 20px; text-align: center;">
                    <h3 style="margin: 0; font-family: Georgia, serif;">KHÔI PHỤC MẬT KHẨU PHÚ QUÝ</h3>
                  </div>
                  <div style="padding: 24px; color: #292524; font-size: 14px; line-height: 1.6;">
                    <p>Xin chào <strong>%s</strong>,</p>
                    <p>Mã OTP xác thực đặt lại mật khẩu của Quý khách là (có hiệu lực trong 15 phút):</p>
                    <div style="text-align: center; margin: 20px 0;">
                      <span style="display: inline-block; font-family: monospace; font-size: 28px; font-weight: bold; letter-spacing: 6px; padding: 12px 24px; background: #fef3c7; color: #92400e; border-radius: 12px; border: 1px dashed #d97706;">
                        %s
                      </span>
                    </div>
                    <p style="font-size: 12px; color: #78716c;">Nếu Quý khách không yêu cầu đặt lại mật khẩu, vui lòng bỏ qua email này.</p>
                  </div>
                </div>
                """.formatted(fullName != null ? fullName : "Quý khách", otpCode);

        dispatchHtmlEmail(toEmail, subject, htmlContent, "Password Reset OTP (" + otpCode + ")");
    }

    /** Thông báo trạng thái yêu cầu đổi trả / bảo hành (RMA). */
    @Async
    public void sendRmaStatusEmail(String toEmail, Order order, String subject, String body) {
        if (toEmail == null || toEmail.isBlank() || order == null) return;
        String htmlContent = """
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e7e5e4; border-radius: 16px; overflow: hidden;">
                  <div style="background: #1c1917; color: #fbbf24; padding: 20px; text-align: center;">
                    <h3 style="margin: 0; font-family: Georgia, serif;">PHÚ QUÝ • ĐỔI TRẢ & BẢO HÀNH</h3>
                  </div>
                  <div style="padding: 24px; color: #292524; font-size: 14px; line-height: 1.6;">
                    <p>Xin chào Quý khách,</p>
                    <p><strong>%s</strong></p>
                    <p>%s</p>
                    <div style="background: #fafaf9; padding: 12px 16px; border-radius: 10px; border: 1px solid #e7e5e4; margin-top: 16px;">
                      Mã đơn hàng: <strong>%s</strong>
                    </div>
                    <p style="font-size: 12px; color: #78716c; margin-top: 20px;">Cần hỗ trợ? Hotline 1900 6868 • Showroom Phú Quý</p>
                  </div>
                </div>
                """.formatted(subject, body, order.getOrderCode());
        dispatchHtmlEmail(toEmail, "[Phú Quý] " + subject, htmlContent, "RMA Update #" + order.getOrderCode());
    }

    private void dispatchHtmlEmail(String toEmail, String subject, String htmlContent, String logContext) {
        if (!isMailConfigured()) {
            log.info("[MAIL SANDBOX FALLBACK] SMTP chưa cấu hình. Giả lập gửi email tới '{}': {} ({})",
                    toEmail, subject, logContext);
            return;
        }

        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            helper.setFrom(mailUsername);
            helper.setTo(toEmail);
            helper.setSubject(subject);
            helper.setText(htmlContent, true);
            mailSender.send(message);
            log.info("Đã gửi email thành công tới '{}': {}", toEmail, logContext);
        } catch (Exception e) {
            log.error("Không thể gửi email tới '{}': {}", toEmail, e.getMessage());
        }
    }
}
