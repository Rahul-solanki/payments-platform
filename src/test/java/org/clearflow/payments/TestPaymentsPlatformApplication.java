package org.clearflow.payments;

import org.springframework.boot.SpringApplication;

public class TestPaymentsPlatformApplication {

    public static void main(String[] args) {
        SpringApplication.from(PaymentsPlatformApplication::main).with(TestcontainersConfiguration.class).run(args);
    }

}
