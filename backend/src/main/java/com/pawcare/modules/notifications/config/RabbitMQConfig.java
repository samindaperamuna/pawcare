package com.pawcare.modules.notifications.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.config.SimpleRabbitListenerContainerFactory;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    @Value("${pawcare.rabbitmq.exchange}")        private String exchange;
    @Value("${pawcare.rabbitmq.queues.email}")    private String emailQueue;
    @Value("${pawcare.rabbitmq.queues.sms}")      private String smsQueue;
    @Value("${pawcare.rabbitmq.queues.push}")     private String pushQueue;
    @Value("${pawcare.rabbitmq.queues.dlq}")      private String dlqQueue;
    @Value("${pawcare.rabbitmq.routing-keys.email}") private String emailKey;
    @Value("${pawcare.rabbitmq.routing-keys.sms}")   private String smsKey;
    @Value("${pawcare.rabbitmq.routing-keys.push}")  private String pushKey;

    // ── Exchange ──────────────────────────────────────────
    @Bean
    public TopicExchange notificationExchange() {
        return ExchangeBuilder.topicExchange(exchange).durable(true).build();
    }

    // ── Dead Letter Queue ─────────────────────────────────
    @Bean
    public Queue deadLetterQueue() {
        return QueueBuilder.durable(dlqQueue).build();
    }

    // ── Queues with DLQ fallback ──────────────────────────
    @Bean
    public Queue emailQueue() {
        return QueueBuilder.durable(emailQueue)
                .withArgument("x-dead-letter-exchange", "")
                .withArgument("x-dead-letter-routing-key", dlqQueue)
                .withArgument("x-message-ttl", 86_400_000) // 24h TTL
                .build();
    }

    @Bean
    public Queue smsQueue() {
        return QueueBuilder.durable(smsQueue)
                .withArgument("x-dead-letter-exchange", "")
                .withArgument("x-dead-letter-routing-key", dlqQueue)
                .withArgument("x-message-ttl", 86_400_000)
                .build();
    }

    @Bean
    public Queue pushQueue() {
        return QueueBuilder.durable(pushQueue)
                .withArgument("x-dead-letter-exchange", "")
                .withArgument("x-dead-letter-routing-key", dlqQueue)
                .withArgument("x-message-ttl", 86_400_000)
                .build();
    }

    // ── Bindings ──────────────────────────────────────────
    @Bean public Binding emailBinding() {
        return BindingBuilder.bind(emailQueue()).to(notificationExchange()).with(emailKey);
    }
    @Bean public Binding smsBinding() {
        return BindingBuilder.bind(smsQueue()).to(notificationExchange()).with(smsKey);
    }
    @Bean public Binding pushBinding() {
        return BindingBuilder.bind(pushQueue()).to(notificationExchange()).with(pushKey);
    }

    // ── JSON message converter ────────────────────────────
    @Bean
    public MessageConverter jsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }

    @Bean
    public RabbitTemplate rabbitTemplate(ConnectionFactory cf) {
        RabbitTemplate template = new RabbitTemplate(cf);
        template.setMessageConverter(jsonMessageConverter());
        return template;
    }

    @Bean
    public SimpleRabbitListenerContainerFactory rabbitListenerContainerFactory(ConnectionFactory cf) {
        SimpleRabbitListenerContainerFactory factory = new SimpleRabbitListenerContainerFactory();
        factory.setConnectionFactory(cf);
        factory.setMessageConverter(jsonMessageConverter());
        factory.setDefaultRequeueRejected(false); // failed messages → DLQ
        return factory;
    }
}
