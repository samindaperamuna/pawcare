package com.pawcare.modules.notifications.channel;

import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;

/**
 * Pluggable channel handler interface.
 * Implement this to add a new notification channel (WhatsApp, Slack, etc.)
 * Spring will auto-discover all implementations on startup.
 */
public interface NotificationChannelHandler {
    NotificationChannel supports();
    void send(NotificationEvent event);
}
