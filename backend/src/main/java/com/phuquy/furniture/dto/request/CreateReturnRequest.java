package com.phuquy.furniture.dto.request;

import com.phuquy.furniture.entity.ReturnRequest;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CreateReturnRequest {

    @NotBlank(message = "Mã đơn hàng không được để trống")
    private String orderCode;

    @NotNull(message = "Loại yêu cầu không được để trống")
    private ReturnRequest.RequestType requestType = ReturnRequest.RequestType.EXCHANGE;

    @NotBlank(message = "Lý do đổi trả / bảo hành không được để trống")
    private String reason;

    private String evidenceImageUrl;
}
