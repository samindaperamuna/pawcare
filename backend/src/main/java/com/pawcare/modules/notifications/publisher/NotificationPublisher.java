package com.pawcare.modules.notifications.publisher;

import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class NotificationPublisher {

    private final RabbitTemplate rabbitTemplate;

    @Value("${pawcare.rabbitmq.exchange}")              private String exchange;
    @Value("${pawcare.rabbitmq.routing-keys.email}")    private String emailKey;
    @Value("${pawcare.rabbitmq.routing-keys.sms}")      private String smsKey;
    @Value("${pawcare.rabbitmq.routing-keys.push}")     private String pushKey;

    /**
     * Publishes a NotificationEvent to all requested channels.
     * Each channel maps to its own routing key → queue → consumer.
     * Non-blocking: returns immediately after publishing.
     */
    public void publish(NotificationEvent event) {
        event.getChannels().forEach(channel -> {
            String routingKey = routingKeyFor(channel);
            try {
                rabbitTemplate.convertAndSend(exchange, routingKey, event);
                log.debug("Published {} event [{}] to channel={} routingKey={}",
                        event.getType(), event.getEventId(), channel, routingKey);
            } catch (Exception ex) {
                log.error("Failed to publish notification event {} to channel {}: {}",
                        event.getEventId(), channel, ex.getMessage(), ex);
                // Don't rethrow — notification failure must never break the main request
            }
        });
    }

    private String routingKeyFor(NotificationChannel channel) {
        return switch (channel) {
            case EMAIL -> emailKey;
            case SMS   -> smsKey;
            case PUSH  -> pushKey;
        };
    }
}
