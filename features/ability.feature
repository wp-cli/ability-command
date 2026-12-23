Feature: Manage abilities registered via the WordPress Abilities API.

  Background:
    Given a WP install

  @less-than-wp-6.9
  Scenario: Require WordPress 6.9 or greater.
    When I try `wp ability list`
    Then STDERR should contain:
      """
      Error: Requires WordPress 6.9 or greater.
      """

  @require-wp-6.9
  Scenario: Register and list abilities.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category for abilities.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => true ),
                  )
              );

              wp_register_ability(
                  'test-plugin/echo-input',
                  array(
                      'label'               => 'Echo Input',
                      'description'         => 'Echoes back the input.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability list`
    Then STDOUT should be a table containing rows:
      | name                       | label           | category       | description              |
      | test-plugin/get-site-title | Get Site Title  | test-category  | Returns the site title.  |
      | test-plugin/echo-input     | Echo Input      | test-category  | Echoes back the input.   |

    When I run `wp ability list --field=name`
    Then STDOUT should contain:
      """
      test-plugin/get-site-title
      """
    And STDOUT should contain:
      """
      test-plugin/echo-input
      """

    When I run `wp ability list --category=test-category`
    Then STDOUT should be a table containing rows:
      | name                       | label           | category       | description              |
      | test-plugin/get-site-title | Get Site Title  | test-category  | Returns the site title.  |

    When I run `wp ability list --category=nonexistent --format=count`
    Then STDOUT should be:
      """
      0
      """

    When I run `wp ability list --format=json`
    Then STDOUT should contain:
      """
      "name":"test-plugin\/get-site-title"
      """

    When I run `wp ability list --category=test-category --format=ids`
    Then STDOUT should be:
      """
      test-plugin/get-site-title test-plugin/echo-input
      """
    And STDERR should be empty

  @require-wp-6.9
  Scenario: Get ability details.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => true ),
                  )
              );
          }
      );
      """

    When I run `wp ability get test-plugin/get-site-title`
    Then STDOUT should be a table containing rows:
      | Field       | Value                       |
      | name        | test-plugin/get-site-title  |
      | label       | Get Site Title              |
      | category    | test-category               |
      | description | Returns the site title.     |

    When I run `wp ability get test-plugin/get-site-title --field=label`
    Then STDOUT should be:
      """
      Get Site Title
      """

    When I run `wp ability get test-plugin/get-site-title --format=json`
    Then STDOUT should be JSON containing:
      """
      {"name":"test-plugin/get-site-title"}
      """

    When I try `wp ability get nonexistent/ability`
    Then STDERR should be:
      """
      Error: Ability 'nonexistent/ability' not found.
      """

  @require-wp-6.9
  Scenario: Execute an ability.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/echo-input',
                  array(
                      'label'               => 'Echo Input',
                      'description'         => 'Echoes back the input.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'                 => 'object',
                          'additionalProperties' => true,
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/add-numbers',
                  array(
                      'label'               => 'Add Numbers',
                      'description'         => 'Adds two numbers.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(
                              'a' => array( 'type' => 'integer' ),
                              'b' => array( 'type' => 'integer' ),
                          ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          $a = isset( $input['a'] ) ? (int) $input['a'] : 0;
                          $b = isset( $input['b'] ) ? (int) $input['b'] : 0;
                          return array( 'sum' => $a + $b );
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/simple-no-input',
                  array(
                      'label'               => 'Simple No Input',
                      'description'         => 'Returns an empty array.',
                      'category'            => 'test-category',
                      'output_schema'       => array(
                          'type' => 'array',
                      ),
                      'execute_callback'    => function ( $input = null ) {
                          return array();
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability run test-plugin/get-site-title`
    Then STDOUT should contain:
      """
      "title":
      """

    When I run `wp ability run test-plugin/echo-input --message=hello`
    Then STDOUT should be JSON containing:
      """
      {"message":"hello"}
      """

    When I run `wp ability run test-plugin/echo-input --input='{"foo":"bar"}'`
    Then STDOUT should be JSON containing:
      """
      {"foo":"bar"}
      """

    When I run `wp ability run test-plugin/add-numbers --a=5 --b=3`
    Then STDOUT should be JSON containing:
      """
      {"sum":8}
      """

    When I run `wp ability run test-plugin/add-numbers --input='{"a":10,"b":20}'`
    Then STDOUT should be JSON containing:
      """
      {"sum":30}
      """

    When I run `wp ability run test-plugin/simple-no-input`
    Then STDOUT should be:
      """
      []
      """

    When I run `wp ability run test-plugin/get-site-title --format=yaml`
    Then STDOUT should contain:
      """
      title:
      """

    When I try `wp ability run nonexistent/ability`
    Then STDERR should be:
      """
      Error: Ability 'nonexistent/ability' not found.
      """

    When I try `wp ability run test-plugin/echo-input --input='invalid json'`
    Then STDERR should be:
      """
      Error: Invalid JSON provided for --input.
      """

  @require-wp-6.9
  Scenario: Check if ability exists.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability exists test-plugin/get-site-title`
    Then the return code should be 0

    When I try `wp ability exists nonexistent/ability`
    Then the return code should be 1

  @require-wp-6.9
  Scenario: Filter abilities by namespace.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => true ),
                  )
              );

              wp_register_ability(
                  'other-plugin/do-something',
                  array(
                      'label'               => 'Do Something',
                      'description'         => 'Does something.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => false ),
                  )
              );
          }
      );
      """

    When I run `wp ability list --namespace=test-plugin --format=count`
    Then STDOUT should contain:
      """
      1
      """

    When I run `wp ability list --namespace=other-plugin --field=name`
    Then STDOUT should contain:
      """
      other-plugin/do-something
      """

    When I run `wp ability list --namespace=nonexistent --format=count`
    Then STDOUT should be:
      """
      0
      """

  @require-wp-6.9
  Scenario: Filter abilities by show_in_rest.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/public-ability',
                  array(
                      'label'               => 'Public Ability',
                      'description'         => 'A public ability.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'public' => true );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => true ),
                  )
              );

              wp_register_ability(
                  'test-plugin/private-ability',
                  array(
                      'label'               => 'Private Ability',
                      'description'         => 'A private ability.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'private' => true );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'show_in_rest' => false ),
                  )
              );
          }
      );
      """

    When I run `wp ability list --namespace=test-plugin --show-in-rest --field=name`
    Then STDOUT should be:
      """
      test-plugin/public-ability
      """

    When I run `wp ability list --namespace=test-plugin --no-show-in-rest --field=name`
    Then STDOUT should be:
      """
      test-plugin/private-ability
      """

  @require-wp-7.1
  Scenario: Display the public flag and its precedence over channel flags.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/public-ability',
                  array(
                      'label'               => 'Public Ability',
                      'description'         => 'A public ability.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'public' => true ),
                  )
              );

              wp_register_ability(
                  'test-plugin/public-not-rest',
                  array(
                      'label'               => 'Public But Not REST',
                      'description'         => 'A public ability hidden from REST.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array(
                          'public' => true,
                          'show_in_rest' => false,
                      ),
                  )
              );

              wp_register_ability(
                  'test-plugin/plain-ability',
                  array(
                      'label'               => 'Plain Ability',
                      'description'         => 'An ability without exposure metadata.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability list --namespace=test-plugin --fields=name,public,show_in_rest`
    Then STDOUT should be a table containing rows:
      | name                        | public | show_in_rest |
      | test-plugin/public-ability  | 1      | 1            |
      | test-plugin/public-not-rest | 1      | 0            |
      | test-plugin/plain-ability   | 0      | 0            |

    When I run `wp ability get test-plugin/public-ability --format=json`
    Then STDOUT should be JSON containing:
      """
      {"public":"1","show_in_rest":"1"}
      """

    When I run `wp ability get test-plugin/public-not-rest --format=json`
    Then STDOUT should be JSON containing:
      """
      {"public":"1","show_in_rest":"0"}
      """

  @require-wp-7.1
  Scenario: Filter abilities by public.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/public-ability',
                  array(
                      'label'               => 'Public Ability',
                      'description'         => 'A public ability.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'public' => true ),
                  )
              );

              wp_register_ability(
                  'test-plugin/internal-ability',
                  array(
                      'label'               => 'Internal Ability',
                      'description'         => 'An ability kept away from clients.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'public' => false ),
                  )
              );
          }
      );
      """

    When I run `wp ability list --namespace=test-plugin --public --field=name`
    Then STDOUT should be:
      """
      test-plugin/public-ability
      """

    When I run `wp ability list --namespace=test-plugin --no-public --field=name`
    Then STDOUT should be:
      """
      test-plugin/internal-ability
      """

  @require-wp-6.9
  Scenario: Inspect raw ability meta.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/channel-ability',
                  array(
                      'label'               => 'Channel Ability',
                      'description'         => 'An ability with channel-specific metadata.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array( 'mcp' => array( 'public' => false ) ),
                  )
              );
          }
      );
      """

    When I run `wp ability get test-plugin/channel-ability --field=meta`
    Then STDOUT should contain:
      """
      "mcp":{"public":false}
      """

    When I run `wp ability get test-plugin/channel-ability`
    Then STDOUT should not contain:
      """
      mcp
      """

  @require-wp-6.9
  Scenario: Display ability annotations.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/annotated-ability',
                  array(
                      'label'               => 'Annotated Ability',
                      'description'         => 'An ability with annotations.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'result' => 'done' );
                      },
                      'permission_callback' => '__return_true',
                      'meta'                => array(
                          'annotations' => array(
                              'readonly'    => true,
                              'destructive' => false,
                              'idempotent'  => true,
                          ),
                      ),
                  )
              );
          }
      );
      """

    When I run `wp ability get test-plugin/annotated-ability --format=json`
    Then STDOUT should be JSON containing:
      """
      {"readonly":"1","destructive":"0","idempotent":"1"}
      """

    When I run `wp ability list --namespace=test-plugin --fields=name,readonly,destructive,idempotent`
    Then STDOUT should be a table containing rows:
      | name                           | readonly | destructive | idempotent |
      | test-plugin/annotated-ability  | 1        | 0           | 1          |

  @require-wp-6.9
  Scenario: Check permission to run an ability.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/allowed-ability',
                  array(
                      'label'               => 'Allowed Ability',
                      'description'         => 'An ability anyone can run.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'allowed' => true );
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/denied-ability',
                  array(
                      'label'               => 'Denied Ability',
                      'description'         => 'An ability no one can run.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'denied' => true );
                      },
                      'permission_callback' => '__return_false',
                  )
              );
          }
      );
      """

    When I run `wp ability can-run test-plugin/allowed-ability`
    Then the return code should be 0

    When I try `wp ability can-run test-plugin/denied-ability`
    Then the return code should be 1

    When I try `wp ability can-run nonexistent/ability`
    Then STDERR should be:
      """
      Error: Ability 'nonexistent/ability' not found.
      """

  @require-wp-6.9
  Scenario: Validate ability input.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/typed-ability',
                  array(
                      'label'               => 'Typed Ability',
                      'description'         => 'An ability with typed input.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(
                              'count' => array( 'type' => 'integer' ),
                              'name'  => array( 'type' => 'string' ),
                          ),
                          'required'   => array( 'count' ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/no-input-ability',
                  array(
                      'label'               => 'No Input Ability',
                      'description'         => 'An ability with no input schema.',
                      'category'            => 'test-category',
                      'execute_callback'    => function ( $input ) {
                          return array( 'no_input' => true );
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability validate test-plugin/typed-ability --count=5 --name=test`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """

    When I run `wp ability validate test-plugin/typed-ability --input='{"count":10,"name":"hello"}'`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """

    When I try `wp ability validate test-plugin/typed-ability --name=test`
    Then STDERR should contain:
      """
      Error:
      """

    When I run `wp ability validate test-plugin/no-input-ability`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """

    When I try `wp ability validate nonexistent/ability`
    Then STDERR should be:
      """
      Error: Ability 'nonexistent/ability' not found.
      """

  @require-wp-6.9
  Scenario: Run an ability that declares a default for its input schema.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/greet',
                  array(
                      'label'               => 'Greet',
                      'description'         => 'Greets a name, defaulting to World.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'    => 'string',
                          'default' => 'World',
                      ),
                      'execute_callback'    => function ( $input ) {
                          return 'Hello, ' . $input . '!';
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/report',
                  array(
                      'label'               => 'Report',
                      'description'         => 'Reports on a scope, defaulting to own.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'default'    => array( 'scope' => 'own' ),
                          'properties' => array(
                              'scope' => array( 'type' => 'string' ),
                          ),
                          'required'   => array( 'scope' ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability run test-plugin/greet`
    Then STDOUT should contain:
      """
      "Hello, World!"
      """

    When I run `wp ability run test-plugin/report`
    Then STDOUT should contain:
      """
      "scope": "own"
      """

  @require-wp-6.9
  Scenario: Run and validate an ability with a scalar input.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/double',
                  array(
                      'label'               => 'Double',
                      'description'         => 'Doubles an integer.',
                      'category'            => 'test-category',
                      'input_schema'        => array( 'type' => 'integer' ),
                      'execute_callback'    => function ( $input ) {
                          return $input * 2;
                      },
                      'permission_callback' => '__return_true',
                  )
              );

              wp_register_ability(
                  'test-plugin/shout',
                  array(
                      'label'               => 'Shout',
                      'description'         => 'Upper-cases a string.',
                      'category'            => 'test-category',
                      'input_schema'        => array( 'type' => 'string' ),
                      'execute_callback'    => function ( $input ) {
                          return strtoupper( $input );
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability run test-plugin/double --input=5`
    Then STDOUT should be:
      """
      10
      """

    When I run `wp ability run test-plugin/shout --input='"hello"'`
    Then STDOUT should be:
      """
      "HELLO"
      """

    When I run `echo 21 | wp ability run test-plugin/double --input=-`
    Then STDOUT should be:
      """
      42
      """

    When I run `wp ability validate test-plugin/double --input=5`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """

    When I try `wp ability validate test-plugin/double --input='"five"'`
    Then STDERR should contain:
      """
      input is not of type integer
      """

    When I try `wp ability run test-plugin/double --input=5 --extra=1`
    Then STDERR should contain:
      """
      cannot be combined
      """

    When I try `wp ability run test-plugin/double --input={nope`
    Then STDERR should contain:
      """
      Invalid JSON provided for --input.
      """

    When I run `echo 5 | wp ability validate test-plugin/double --input=-`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """

    When I try `echo five | wp ability validate test-plugin/double --input=-`
    Then STDERR should contain:
      """
      Invalid JSON provided for --input.
      """

    When I run `echo 5 | wp ability can-run test-plugin/double --input=-`
    Then the return code should be 0

    When I try `wp ability run test-plugin/double --input=null`
    Then STDERR should contain:
      """
      Invalid JSON provided for --input.
      """

    When I try `wp ability validate test-plugin/double --input=null`
    Then STDERR should contain:
      """
      Invalid JSON provided for --input.
      """

    When I try `echo null | wp ability run test-plugin/double --input=-`
    Then STDERR should contain:
      """
      Invalid JSON provided for --input.
      """

    When I try `wp ability run test-plugin/double --input="[1]" --extra=x`
    Then STDERR should contain:
      """
      Individual field arguments cannot be combined with a non-object --input value.
      """

    When I try `wp ability validate test-plugin/double --input="[]" --extra=x`
    Then STDERR should contain:
      """
      Individual field arguments cannot be combined with a non-object --input value.
      """

    When I try `wp ability can-run test-plugin/double --input="[]" --extra=x`
    Then STDERR should contain:
      """
      Individual field arguments cannot be combined with a non-object --input value.
      """

  @require-wp-6.9
  Scenario: Reject non-scalar --input configured in wp-cli.yml.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/echo-input',
                  array(
                      'label'               => 'Echo Input',
                      'description'         => 'Echoes back the input.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'                 => 'object',
                          'additionalProperties' => true,
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """
    And a wp-cli.yml file:
      """
      ability run:
        input:
          a: 10
          b: 20
      ability can-run:
        input:
          a: 10
          b: 20
      ability validate:
        input:
          a: 10
          b: 20
      """

    When I try `wp ability run test-plugin/echo-input`
    Then STDERR should be:
      """
      Error: Invalid JSON provided for --input.
      """
    And STDOUT should be empty
    And the return code should be 1

    When I try `wp ability can-run test-plugin/echo-input`
    Then STDERR should be:
      """
      Error: Invalid JSON provided for --input.
      """
    And STDOUT should be empty
    And the return code should be 1

    When I try `wp ability validate test-plugin/echo-input`
    Then STDERR should be:
      """
      Error: Invalid JSON provided for --input.
      """
    And STDOUT should be empty
    And the return code should be 1

  @require-wp-6.9
  Scenario: Output formats of list, get and run.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/get-site-title',
                  array(
                      'label'               => 'Get Site Title',
                      'description'         => 'Returns the site title.',
                      'category'            => 'test-category',
                      'execute_callback'    => function () {
                          return array( 'title' => get_bloginfo( 'name' ) );
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability list --namespace=test-plugin --format=csv`
    Then STDOUT should be:
      """
      name,label,category,description
      test-plugin/get-site-title,"Get Site Title",test-category,"Returns the site title."
      """

    When I run `wp ability list --namespace=test-plugin --format=yaml`
    Then STDOUT should contain:
      """
      name: test-plugin/get-site-title
      """
    And STDOUT should contain:
      """
      category: test-category
      """

    When I run `wp ability get test-plugin/get-site-title --format=csv --fields=name,label,category`
    Then STDOUT should be:
      """
      Field,Value
      name,test-plugin/get-site-title
      label,"Get Site Title"
      category,test-category
      """

    When I run `wp ability get test-plugin/get-site-title --format=yaml --fields=name,label`
    Then STDOUT should contain:
      """
      name: test-plugin/get-site-title
      """
    And STDOUT should contain:
      """
      label: Get Site Title
      """

    When I run `wp ability run test-plugin/get-site-title --format=var_export`
    Then STDOUT should contain:
      """
      'title' =>
      """

    When I run `wp ability run test-plugin/get-site-title --format=json`
    Then STDOUT should contain:
      """
      "title":
      """

  @require-wp-6.9
  Scenario: Report an error when an ability returns output that does not match its schema.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/bad-output',
                  array(
                      'label'               => 'Bad Output',
                      'description'         => 'Returns a string although its output schema says integer.',
                      'category'            => 'test-category',
                      'output_schema'       => array( 'type' => 'integer' ),
                      'execute_callback'    => function () {
                          return 'not-an-integer';
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I try `wp ability run test-plugin/bad-output`
    Then the return code should be 1
    And STDERR should contain:
      """
      Reason: output is not of type integer.
      """
    And STDOUT should be empty

  @require-wp-6.9
  Scenario: Treat omitted input the same in run, can-run and validate.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/opt',
                  array(
                      'label'               => 'Optional',
                      'description'         => 'Takes optional input.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(
                              'x' => array( 'type' => 'string' ),
                          ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return 'ok';
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I run `wp ability can-run test-plugin/opt`
    Then the return code should be 0

    When I run `wp ability validate test-plugin/opt`
    Then STDOUT should contain:
      """
      Success: Input is valid.
      """

    When I run `wp ability run test-plugin/opt`
    Then STDOUT should contain:
      """
      ok
      """

  @require-wp-7.2
  Scenario: Check permission and validate input after sanitization.
    Given a wp-content/mu-plugins/test-ability.php file:
      """
      <?php
      add_action(
          'wp_abilities_api_categories_init',
          function () {
              wp_register_ability_category(
                  'test-category',
                  array(
                      'label'       => 'Test Category',
                      'description' => 'A test category.',
                  )
              );
          }
      );

      add_action(
          'wp_abilities_api_init',
          function () {
              wp_register_ability(
                  'test-plugin/purge',
                  array(
                      'label'               => 'Purge',
                      'description'         => 'Dry runs are open to all, real purges need manage_options.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(
                              'dry_run' => array( 'type' => 'boolean' ),
                          ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => function ( $input ) {
                          return ! empty( $input['dry_run'] ) || current_user_can( 'manage_options' );
                      },
                  )
              );

              wp_register_ability(
                  'test-plugin/title',
                  array(
                      'label'               => 'Title',
                      'description'         => 'An ability with a sanitized string input.',
                      'category'            => 'test-category',
                      'input_schema'        => array(
                          'type'       => 'object',
                          'properties' => array(
                              'title' => array(
                                  'type'      => 'string',
                                  'format'    => 'text-field',
                                  'minLength' => 1,
                              ),
                          ),
                      ),
                      'execute_callback'    => function ( $input ) {
                          return $input;
                      },
                      'permission_callback' => '__return_true',
                  )
              );
          }
      );
      """

    When I try `wp ability run test-plugin/purge --dry_run=false`
    Then the return code should be 1

    When I try `wp ability can-run test-plugin/purge --dry_run=false`
    Then the return code should be 1

    When I try `wp ability can-run test-plugin/purge --input='{"dry_run":"false"}'`
    Then the return code should be 1

    When I run `wp ability can-run test-plugin/purge --dry_run=true`
    Then the return code should be 0

    When I run `wp ability can-run test-plugin/purge --dry_run=false --user=admin`
    Then the return code should be 0

    When I try `wp ability run test-plugin/title --input='{"title":"<b></b>"}'`
    Then STDERR should contain:
      """
      must be at least 1 character long
      """

    When I try `wp ability validate test-plugin/title --input='{"title":"<b></b>"}'`
    Then STDERR should contain:
      """
      must be at least 1 character long
      """
    And STDOUT should not contain:
      """
      Success
      """

    When I run `wp ability validate test-plugin/title --title="<b>Hi</b>"`
    Then STDOUT should be:
      """
      Success: Input is valid.
      """
