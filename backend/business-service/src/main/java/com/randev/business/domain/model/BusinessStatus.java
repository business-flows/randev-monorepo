package com.randev.business.domain.model;

/**
 * Status of a business on the platform.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public enum BusinessStatus {
    /** New business awaiting platform approval */
    PENDING,
    /** Business approved and fully operational */
    ACTIVE,
    /** Business temporarily or permanently suspended */
    SUSPENDED
}
