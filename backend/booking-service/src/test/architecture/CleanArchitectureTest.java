package com.randev.booking.architecture;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.lang.ArchRule;
import com.tngtech.archunit.lang.syntax.ArchRuleDefinition;
import com.tngtech.archunit.library.Architectures;
import com.tngtech.archunit.library.dependencies.SlicesRuleDefinition;

import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

/**
 * ArchUnit tests enforcing Clean Architecture layer boundaries.
 * Ensures no forbidden dependencies between layers.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
class CleanArchitectureTest {

    private static final String BASE_PACKAGE = "com.randev.booking";
    private static JavaClasses importedClasses;

    @BeforeAll
    static void setUp() {
        importedClasses = new ClassFileImporter()
                .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
                .importPackages(BASE_PACKAGE);
    }

    @Test
    void domainShouldNotDependOnFrameworks() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..domain..")
                .should()
                .dependOnClassesThat()
                .resideInAnyPackage(
                        "org.springframework..",
                        "jakarta.persistence..",
                        "jakarta.validation..",
                        "org.hibernate.."
                )
                .because("Domain layer must be framework-free per Clean Architecture");

        rule.check(importedClasses);
    }

    @Test
    void domainShouldNotDependOnApplication() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..domain..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..application..")
                .because("Domain must not depend on application layer");

        rule.check(importedClasses);
    }

    @Test
    void domainShouldNotDependOnInfrastructure() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..domain..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..infrastructure..")
                .because("Domain must not depend on infrastructure layer");

        rule.check(importedClasses);
    }

    @Test
    void domainShouldNotDependOnApi() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..domain..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..api..")
                .because("Domain must not depend on API layer");

        rule.check(importedClasses);
    }

    @Test
    void applicationShouldNotDependOnInfrastructure() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..application..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..infrastructure..")
                .because("Application must not depend on infrastructure layer");

        rule.check(importedClasses);
    }

    @Test
    void applicationShouldNotDependOnApi() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..application..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..api..")
                .because("Application must not depend on API layer");

        rule.check(importedClasses);
    }

    @Test
    void apiShouldNotDependOnInfrastructure() {
        ArchRule rule = ArchRuleDefinition.noClasses()
                .that()
                .resideInAPackage("..api..")
                .should()
                .dependOnClassesThat()
                .resideInAPackage("..infrastructure..")
                .because("API must not depend on infrastructure layer directly");

        rule.check(importedClasses);
    }

    @Test
    void shouldFollowLayeredArchitecture() {
        Architectures.layeredArchitecture()
                .consideringAllDependencies()
                .layer("Domain").definedBy("..domain..")
                .layer("Application").definedBy("..application..")
                .layer("Infrastructure").definedBy("..infrastructure..")
                .layer("API").definedBy("..api..")
                .whereLayer("API").mayNotBeAccessedByAnyLayer()
                .whereLayer("Infrastructure").mayNotBeAccessedByAnyLayer()
                .whereLayer("Application").mayOnlyBeAccessedByLayers("API", "Infrastructure")
                .whereLayer("Domain").mayOnlyBeAccessedByLayers("Application", "Infrastructure", "API")
                .check(importedClasses);
    }

    @Test
    void noCyclicDependencies() {
        SlicesRuleDefinition.slices()
                .matching("com.randev.booking.(*)..")
                .should().beFreeOfCycles()
                .check(importedClasses);
    }
}
