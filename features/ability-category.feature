Feature: Manage ability categories registered via the WordPress Abilities API.

  Background:
    Given a WP install

  @less-than-wp-6.9
  Scenario: Require WordPress 6.9 or greater.
    When I try `wp ability category list`
    Then STDERR should contain:
      """
      Error: Requires WordPress 6.9 or greater.
      """

  @require-wp-6.9
  Scenario: List ability categories.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-content',
                  array(
                      'label'       => 'Content',
                      'description' => 'Content management abilities.',
                  )
              );

              wp_register_ability_category(
                  'test-ai',
                  array(
                      'label'       => 'AI',
                      'description' => 'AI-powered abilities.',
                  )
              );
          }
      );
      """

    When I run `wp ability category list`
    Then STDOUT should be a table containing rows:
      | slug         | label   | description                   |
      | test-content | Content | Content management abilities. |
      | test-ai      | AI      | AI-powered abilities.         |

    When I run `wp ability category list --fields=slug,label`
    Then STDOUT should be a table containing rows:
      | slug         | label   |
      | test-content | Content |
      | test-ai      | AI      |
    And STDOUT should not contain:
      """
      Content management abilities.
      """

    When I run `wp ability category list --fields=slug --format=csv`
    Then STDOUT should match /^slug\n/
    And STDOUT should match /^test-content$/m
    And STDOUT should match /^test-ai$/m

    When I run `wp ability category list --field=slug`
    Then STDOUT should contain:
      """
      test-content
      """
    And STDOUT should contain:
      """
      test-ai
      """

    When I run `wp ability category list --format=json`
    Then STDOUT should contain:
      """
      {"slug":"test-content"
      """

    When I run `wp ability category list --format=ids`
    Then STDOUT should match /^[a-z0-9-]+( [a-z0-9-]+)*$/
    And STDOUT should match /(?:^| )test-content(?: |$)/
    And STDOUT should match /(?:^| )test-ai(?: |$)/
    And STDERR should be empty

    When I run `wp ability category list --format=ids --field=slug`
    Then STDOUT should match /^test-content$/m
    And STDOUT should match /^test-ai$/m
    And STDERR should be empty

    When I run `wp ability category list --format=ids --field=label`
    Then STDOUT should match /^Content$/m
    And STDOUT should match /^AI$/m
    And STDERR should be empty

  @require-wp-6.9
  Scenario: Get ability category details.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-content',
                  array(
                      'label'       => 'Content',
                      'description' => 'Content management abilities.',
                  )
              );
          }
      );
      """

    When I run `wp ability category get test-content`
    Then STDOUT should be a table containing rows:
      | Field       | Value                         |
      | slug        | test-content                  |
      | label       | Content                       |
      | description | Content management abilities. |

    When I run `wp ability category get test-content --field=label`
    Then STDOUT should be:
      """
      Content
      """

    When I run `wp ability category get test-content --fields=slug,label`
    Then STDOUT should be a table containing rows:
      | Field | Value        |
      | slug  | test-content |
      | label | Content      |
    And STDOUT should not contain:
      """
      description
      """
    And STDOUT should not contain:
      """
      meta
      """

    When I run `wp ability category get test-content --fields=slug,meta --format=json`
    Then STDOUT should be:
      """
      {"slug":"test-content","meta":"{}"}
      """

    When I run `wp ability category get test-content --format=json`
    Then STDOUT should be JSON containing:
      """
      {"slug":"test-content"}
      """

    When I try `wp ability category get nonexistent`
    Then STDERR should be:
      """
      Error: Ability category 'nonexistent' not found.
      """

  @require-wp-6.9
  Scenario: Check if ability category exists.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-content',
                  array(
                      'label'       => 'Content',
                      'description' => 'Content management abilities.',
                  )
              );
          }
      );
      """

    When I run `wp ability category exists test-content`
    Then the return code should be 0

    When I try `wp ability category exists nonexistent`
    Then the return code should be 1

  @require-wp-6.9
  Scenario: Get ability category with meta.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'custom-meta',
                  array(
                      'label'       => 'Custom Meta Category',
                      'description' => 'A category with custom meta.',
                      'meta'        => array(
                          'custom_key' => 'custom_value',
                          'version'    => '1.0',
                      ),
                  )
              );

              wp_register_ability_category(
                  'no-meta',
                  array(
                      'label'       => 'No Meta Category',
                      'description' => 'A category without custom meta.',
                  )
              );
          }
      );
      """

    When I run `wp ability category get custom-meta --format=json`
    Then STDOUT should be JSON containing:
      """
      {"meta":"{\"custom_key\":\"custom_value\",\"version\":\"1.0\"}"}
      """

    When I run `wp ability category get no-meta --field=meta`
    Then STDOUT should be:
      """
      {}
      """

  @require-wp-6.9
  Scenario: Output formats of category list and get.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-content',
                  array(
                      'label'       => 'Content',
                      'description' => 'Content management abilities.',
                  )
              );
          }
      );
      """

    When I run `wp ability category list --format=csv`
    Then STDOUT should contain:
      """
      slug,label,description
      """
    And STDOUT should contain:
      """
      test-content,Content,"Content management abilities."
      """

    When I run `wp ability category list --format=yaml`
    Then STDOUT should contain:
      """
      slug: test-content
      """

    When I run `wp ability category get test-content --format=csv`
    Then STDOUT should be:
      """
      Field,Value
      slug,test-content
      label,Content
      description,"Content management abilities."
      meta,{}
      """

    When I run `wp ability category get test-content --format=yaml`
    Then STDOUT should contain:
      """
      slug: test-content
      """
    And STDOUT should contain:
      """
      label: Content
      """
