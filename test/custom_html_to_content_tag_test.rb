# frozen_string_literal: true

require_relative "test_helper"

class CustomHtmlToContentTagTest < Test::Unit::TestCase

  include TestHelper

  ##============================================================##
  ## Basic conversions
  ##============================================================##
  def test_simple_tag_with_erb
    source = '<div class="card"><%= t("title") %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, t("title"), :class => "card") %>', result)
  end

  def test_tag_without_attributes
    source = "<span><%= @name %></span>"
    result = autocorrect(source)
    assert_equal("<%= content_tag(:span, @name) %>", result)
  end

  def test_multiple_attributes
    source = '<div class="foo" id="bar"><%= content %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, content, :class => "foo", :id => "bar") %>', result)
  end

  ##============================================================##
  ## Data attributes
  ##============================================================##

  def test_data_attributes
    source = '<div data-controller="modal"><%= content %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, content, :"data-controller" => "modal") %>', result)
  end

  def test_data_attribute_with_json_double_quotes
    source = %(<div data-config='["a", "b"]'><%= content %></div>)
    result = autocorrect(source)
    assert_equal(%(<%= content_tag(:div, content, :"data-config" => '["a", "b"]') %>), result)
  end

  ##============================================================##
  ## ERB in attributes
  ##============================================================##

  def test_pure_erb_attribute
    source = '<div class="<%= "active" if @active %>"><%= content %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, content, :class => ("active" if @active)) %>', result)
  end

  def test_mixed_erb_attribute
    source = '<div class="btn <%= @style %>"><%= content %></div>'
    result = autocorrect(source)
    assert_equal("<%= content_tag(:div, content, :class => \"btn \#{@style}\") %>", result)
  end

  ##============================================================##
  ## If/unless modifiers in content
  ##============================================================##

  def test_if_modifier_moved_outside
    source = '<div class="mb"><%= value if value.present? %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, value, :class => "mb") if value.present? %>', result)
  end

  def test_unless_modifier_moved_outside
    source = "<span><%= @error unless @valid %></span>"
    result = autocorrect(source)
    assert_equal("<%= content_tag(:span, @error) unless @valid %>", result)
  end

  ##============================================================##
  ## Method calls needing parentheses
  ##============================================================##

  def test_method_call_without_parens_wrapped
    source = '<div class="x"><%= tag t("add"), path, :class => "btn" %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, (tag t("add"), path, :class => "btn"), :class => "x") %>', result)
  end

  def test_method_call_with_parens_not_wrapped
    source = '<div><%= link_to("text", path) %></div>'
    result = autocorrect(source)
    # link_to is excluded, so no conversion
    assert_equal('<div><%= link_to("text", path) %></div>', result)
  end

  ##============================================================##
  ## Custom tag names (with hyphens)
  ##============================================================##

  def test_custom_tag_with_hyphen
    source = "<x-card><%= content %></x-card>"
    result = autocorrect(source)
    assert_equal('<%= content_tag("x-card", content) %>', result)
  end

  def test_custom_tag_with_class
    source = '<my-component class="styled"><%= content %></my-component>'
    result = autocorrect(source)
    assert_equal('<%= content_tag("my-component", content, :class => "styled") %>', result)
  end

  ##============================================================##
  ## Excluded methods
  ##============================================================##

  def test_yield_not_converted
    source = '<div class="container"><%= yield %></div>'
    result = autocorrect(source)
    assert_equal('<div class="container"><%= yield %></div>', result)
  end

  def test_render_not_converted
    source = '<div><%= render "partial" %></div>'
    result = autocorrect(source)
    assert_equal('<div><%= render "partial" %></div>', result)
  end

  def test_content_tag_not_converted
    source = '<div><%= content_tag(:span, "text") %></div>'
    result = autocorrect(source)
    assert_equal('<div><%= content_tag(:span, "text") %></div>', result)
  end

  def test_link_to_not_converted
    source = '<div><%= link_to "Home", root_path %></div>'
    result = autocorrect(source)
    assert_equal('<div><%= link_to "Home", root_path %></div>', result)
  end

  def test_image_tag_not_converted
    source = '<div><%= image_tag "logo.png" %></div>'
    result = autocorrect(source)
    assert_equal('<div><%= image_tag "logo.png" %></div>', result)
  end

  def test_cloudphoto_image_tag_not_converted
    source = '<div class="cover"><%= cloudphoto_image_tag(@blog.picture.url, :widths => [600, 1200]) %></div>'
    result = autocorrect(source)
    assert_equal('<div class="cover"><%= cloudphoto_image_tag(@blog.picture.url, :widths => [600, 1200]) %></div>', result)
  end

  def test_wysiwyg_display_content_not_converted
    source = '<div class="prose"><%= wysiwyg_display_content(@blog.content) %></div>'
    result = autocorrect(source)
    assert_equal('<div class="prose"><%= wysiwyg_display_content(@blog.content) %></div>', result)
  end

  ##============================================================##
  ## Form builder methods
  ##============================================================##

  def test_form_builder_input_not_converted
    source = "<div><%= f.input :name %></div>"
    result = autocorrect(source)
    assert_equal("<div><%= f.input :name %></div>", result)
  end

  def test_form_builder_text_field_not_converted
    source = "<div><%= form.text_field :email %></div>"
    result = autocorrect(source)
    assert_equal("<div><%= form.text_field :email %></div>", result)
  end

  ##============================================================##
  ## Nested tags - only innermost converted
  ##============================================================##

  def test_nested_tags_only_innermost_converted
    source = <<~ERB.chomp
      <div class="container">
        <div class="row">
          <%= t("hello") %>
        </div>
      </div>
    ERB

    result = autocorrect(source)

    expected = <<~ERB.chomp
      <div class="container">
        <%= content_tag(:div, t("hello"), :class => "row") %>
      </div>
    ERB

    assert_equal(expected, result)
  end

  def test_deeply_nested_tags_only_innermost_converted
    source = <<~ERB.chomp
      <div class="a">
        <div class="b">
          <div class="c">
            <%= content %>
          </div>
        </div>
      </div>
    ERB

    result = autocorrect(source)

    expected = <<~ERB.chomp
      <div class="a">
        <div class="b">
          <%= content_tag(:div, content, :class => "c") %>
        </div>
      </div>
    ERB

    assert_equal(expected, result)
  end

  ##============================================================##
  ## Excluded HTML tags
  ##============================================================##

  def test_table_tags_not_converted
    source = "<td><%= @value %></td>"
    result = autocorrect(source)
    assert_equal("<td><%= @value %></td>", result)
  end

  def test_tr_not_converted
    source = "<tr><%= content %></tr>"
    result = autocorrect(source)
    assert_equal("<tr><%= content %></tr>", result)
  end

  ##============================================================##
  ## Edge cases
  ##============================================================##

  def test_tag_with_text_and_erb_not_converted
    source = "<div>Hello <%= @name %></div>"
    result = autocorrect(source)
    assert_equal("<div>Hello <%= @name %></div>", result)
  end

  def test_tag_with_multiple_erb_not_converted
    source = "<div><%= @first %> <%= @last %></div>"
    result = autocorrect(source)
    assert_equal("<div><%= @first %> <%= @last %></div>", result)
  end

  def test_erb_statement_not_converted
    source = "<div><% do_something %></div>"
    result = autocorrect(source)
    assert_equal("<div><% do_something %></div>", result)
  end

  def test_void_elements_not_converted
    source = "<input><%= @value %></input>"
    offenses = run_linter(source)
    assert_true(offenses.empty?)
  end

  def test_self_closing_tag_not_matched
    source = "<br /><%= content %>"
    offenses = run_linter(source)
    assert_true(offenses.empty?)
  end

  ##============================================================##
  ## Real-world cases from conversation
  ##============================================================##

  def test_if_modifier_with_method_chain
    # Case: <%= last_evolution.new_value if last_evolution.new_value.present? %>
    source = '<div class="mb"><%= last_evolution.new_value if last_evolution.new_value.present? %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, last_evolution.new_value, :class => "mb") if last_evolution.new_value.present? %>', result)
  end

  def test_multiple_data_attributes
    # Case: multiple data attributes with different quote styles
    source = %(<div class="fs-normal" data-toto='["vertical", "individual"]' data-tata="building"><%= t("app.buildings.singular") %></div>)
    result = autocorrect(source)
    assert_equal(%(<%= content_tag(:div, t("app.buildings.singular"), :class => "fs-normal", :"data-toto" => '["vertical", "individual"]', :"data-tata" => "building") %>), result)
  end

  def test_nested_tags_with_yield_not_converted
    # Case: yield in nested structure should not convert any parent
    source = <<~ERB.chomp
      <div class="container my-2">
        <div class="row mt-2">
          <div class="col-lg-8 flex-grow-1">
            <%= yield %>
          </div>
        </div>
      </div>
    ERB

    result = autocorrect(source)

    # Nothing should change because yield is excluded
    assert_equal(source, result)
  end

  def test_erb_attribute_with_unless_modifier
    # Case: attribute with unless modifier
    source = '<div class="<%= "hidden" unless @visible %>"><%= content %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, content, :class => ("hidden" unless @visible)) %>', result)
  end

  def test_method_with_hash_argument_no_parens
    # Case: method call with hash argument without parentheses
    source = '<div class="text-center"><%= tag t("app.add.user"), backoffice_path(@agency), :class => "btn btn-primary" %></div>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:div, (tag t("app.add.user"), backoffice_path(@agency), :class => "btn btn-primary"), :class => "text-center") %>', result)
  end

  def test_simple_variable_content
    # Case: simple variable as content
    source = '<span class="badge"><%= @count %></span>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:span, @count, :class => "badge") %>', result)
  end

  def test_method_with_parentheses_not_wrapped
    # Case: method call WITH parentheses should NOT be wrapped again
    source = "<div><%= format_date(created_at) %></div>"
    result = autocorrect(source)
    assert_equal("<%= content_tag(:div, format_date(created_at)) %>", result)
  end

  def test_ternary_in_content
    # Case: ternary operator in content
    source = '<span><%= @active ? "Yes" : "No" %></span>'
    result = autocorrect(source)
    assert_equal('<%= content_tag(:span, @active ? "Yes" : "No") %>', result)
  end

  def test_nested_divs_with_erb_attribute_not_converted
    # Case: nested divs where outer has ERB in attribute - should not cascade
    source = <<~ERB.chomp
      <div class="immosquare-tab-content">
        <div class="<%= "active" if @selected_index == 1 %>" data-immosquare-tab="tab1">
          <%= modal_save_button_html %>
        </div>
      </div>
    ERB

    result = autocorrect(source)

    # Only the innermost div should be converted, outer div stays as HTML
    expected = <<~ERB.chomp
      <div class="immosquare-tab-content">
        <%= content_tag(:div, modal_save_button_html, :class => ("active" if @selected_index == 1), :"data-immosquare-tab" => "tab1") %>
      </div>
    ERB

    assert_equal(expected, result)
  end

  def test_attribute_with_erb_interpolation_preserves_inner_quotes
    # Case: for="substep_<%= hash["id"] %>" should not escape quotes inside #{}
    source = '<label for="substep_<%= substep_hash["id"] %>"><%= substep_hash["name"] %></label>'
    result = autocorrect(source)
    assert_equal("<%= content_tag(:label, substep_hash[\"name\"], :for => \"substep_\#{substep_hash[\"id\"]}\") %>", result)
  end

  ##============================================================##
  ## JS/TS template files — HTML inside JS string literals must
  ## stay verbatim. Promoting it to content_tag breaks the host
  ## string (attribute quoting collides with the surrounding
  ## quote, and any wrapping `j()` no longer JS-escapes the full
  ## HTML). The cop must short-circuit on these filenames.
  ##============================================================##
  def test_js_erb_with_j_wrapped_erb_not_converted
    source = %(el.insertAdjacentHTML("afterbegin", "<div class='alert'><%= j errors.join(', ') %></div>"))
    result = autocorrect(source, :filename => "foo.js.erb")
    assert_equal(source, result)
  end

  def test_js_erb_simple_div_not_converted
    source = %(el.innerHTML = "<div class='x'><%= name %></div>")
    result = autocorrect(source, :filename => "foo.js.erb")
    assert_equal(source, result)
  end

  def test_ts_erb_not_converted
    source = %(let html: string = "<span class='b'><%= label %></span>")
    result = autocorrect(source, :filename => "bar.ts.erb")
    assert_equal(source, result)
  end

  def test_jsx_erb_not_converted
    source = %(const tpl = "<div class='card'><%= title %></div>")
    result = autocorrect(source, :filename => "widget.jsx.erb")
    assert_equal(source, result)
  end

  def test_tsx_erb_not_converted
    source = %(const tpl = "<div class='card'><%= title %></div>")
    result = autocorrect(source, :filename => "widget.tsx.erb")
    assert_equal(source, result)
  end

  def test_mjs_erb_not_converted
    source = %(export const html = "<p class='m'><%= text %></p>")
    result = autocorrect(source, :filename => "esm.mjs.erb")
    assert_equal(source, result)
  end

  def test_js_erb_uppercase_extension_not_converted
    source = %(el.innerHTML = "<div class='x'><%= name %></div>")
    result = autocorrect(source, :filename => "FOO.JS.ERB")
    assert_equal(source, result)
  end

  def test_html_erb_still_converts
    ##============================================================##
    ## Sanity check — the JS guard must not regress .html.erb
    ## conversion (most common case).
    ##============================================================##
    source = '<div class="card"><%= title %></div>'
    result = autocorrect(source, :filename => "show.html.erb")
    assert_equal('<%= content_tag(:div, title, :class => "card") %>', result)
  end

  def test_js_erb_no_offenses_reported
    source = %(el.innerHTML = "<div class='x'><%= name %></div>")
    offenses = run_linter(source, :filename => "foo.js.erb")
    assert_true(offenses.empty?)
  end

  ##============================================================##
  ## Tags that content_tag cannot express without losing an
  ## attribute, escaping a value twice or breaking the Ruby
  ##============================================================##
  def test_inexpressible_tags_not_converted
    [
      '<div <%= attrs %>><%= x %></div>',
      '<div class="k" <%= "hidden" if z %>><%= x %></div>',
      '<div data-<%= k %>="v"><%= x %></div>',
      '<div class="a <% if y %>b<% end %>"><%= x %></div>',
      '<div title="Tom &amp; Jerry"><%= x %></div>',
      '<h<%= n %>><%= x %></h<%= n %>>',
      '<p><%= x # note %></p>',
      '<p><%= x.y rescue "z" %></p>'
    ].each {|source| assert_equal(source, autocorrect(source)) }
  end

  def test_several_erb_in_an_attribute_are_all_kept
    assert_equal('<%= content_tag(:div, x, :class => "#{a} #{b}") %>', autocorrect('<div class="<%= a %> <%= b %>"><%= x %></div>'))
  end

  ##============================================================##
  ## HTML text is literal: the Ruby string must evaluate to the
  ## very same characters
  ##============================================================##
  def test_static_values_are_escaped
    ['\\d+\\n', 'a #{b} #c', '{"a":"\\\\d\\n"}', '"\\'].each do |value|
      quote  = value.include?('"') ? "'" : '"'
      result = autocorrect("<div data-x=#{quote}#{value}#{quote}><%= x %></div>")

      literal = result[/:"data-x" => (.+)\) %>\z/, 1]
      assert_equal(value, Prism.parse(literal).value.statements.body.first.unescaped)
    end
  end

end
