Feature: Find version for WordPress install

  Scenario: Verify core version
    Given a WP install
    # May produce a warning if the checksums for the version being replaced cannot be retrieved, e.g. for a development build.
    And I try `wp core download --version=4.4.2 --force`
    And the return code should be 0

    When I run `wp core version`
    Then STDOUT should be:
      """
      4.4.2
      """

    When I run `wp core version --extra`
    Then STDOUT should be:
      """
      WordPress version: 4.4.2
      Database revision: 35700
      TinyMCE version:   4.208 (4208-20151113)
      Package language:  en_US
      """

  Scenario: Installing WordPress for a non-default locale and verify core extended version information.
    Given an empty directory
    And an empty cache

    When I run `wp core download --version=4.4.2 --locale=de_DE`
    Then STDOUT should contain:
      """
      Success: WordPress downloaded.
      """

    When I run `wp core version --extra`
    Then STDOUT should be:
      """
      WordPress version: 4.4.2
      Database revision: 35700
      TinyMCE version:   4.208 (4208-20151113)
      Package language:  de_DE
      """

  Scenario: Handle version assignments without a terminating semicolon
    Given an empty directory
    And a wp-includes/version.php file:
      """
      <?php
      // WordPress version.
      $wp_version = '6.8';
      // Trailing comment without a semicolon to keep the slice non-empty.
      """
    And "'6.8';" replaced with "'6.8'" in the wp-includes/version.php file

    When I run `wp core version`
    Then STDOUT should be:
      """
      """
    And STDERR should be empty

    When I run `wp core version --extra`
    Then STDOUT should match /^WordPress version: $/m
    And STDOUT should match /^Database revision: $/m
    And STDOUT should match /^TinyMCE version:   $/m
    And STDOUT should match /^Package language:  en_US$/m
    And STDERR should be empty

    Given a wp-includes/version.php file:
      """
      <?php
      // WordPress version.
      $wp_version = '6.8';

      $wp_db_version = 60717;

      $tinymce_version = '49110-20201110';
      """
    And "'49110-20201110';" replaced with "'49110-20201110'" in the wp-includes/version.php file

    When I run `wp core version --extra`
    Then STDOUT should match /^WordPress version: 6\.8$/m
    And STDOUT should match /^Database revision: 60717$/m
    And STDOUT should match /^TinyMCE version:   $/m
    And STDOUT should match /^Package language:  en_US$/m
    And STDERR should be empty
