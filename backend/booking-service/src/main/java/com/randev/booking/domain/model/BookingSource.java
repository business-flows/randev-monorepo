package com.randev.booking.domain.model;

/**
 * Identifies the channel through which a booking was created.
 * Used for analytics and routing notifications appropriately.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public enum BookingSource {
    /** Native mobile application */
    APP,
    /** Web browser application */
    WEB,
    /** Walk-in or front-desk booking by staff */
    WALK_IN,
    /** WhatsApp messaging channel */
    WHATSAPP,
    /** Facebook Messenger channel */
    MESSENGER,
    /** Telegram messaging channel */
    TELEGRAM,
    /** AI conversational bot */
    AI_BOT
}
