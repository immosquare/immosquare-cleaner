module RuboCop
  module Cop
    module CustomCops
      module Style
        ##============================================================##
        ## This cop identifies usage of short Font Awesome prefix styles (e.g., 'fas', 'far', 'fal')
        ## and suggests replacing them with the long version style (which is the standard since v6).
        ##
        ## Doc : https://docs.fontawesome.com/web/setup/upgrade/whats-changed#full-style-names
        ##
        ## @example
        ## bad
        ## font_awesome_icon("fas fa-user")
        ## font_awesome_icon("far fa-circle-info")
        ## font_awesome_icon("fal fa-bell")
        ##
        ## good
        ## font_awesome_icon("fa-solid fa-user")
        ## font_awesome_icon("fa-regular fa-circle-info")
        ## font_awesome_icon("fa-light fa-bell")
        ##============================================================##
        class FontAwesomeNormalization < RuboCop::Cop::Base

          extend AutoCorrector

          MSG = "Use long version Font Awesome style prefix instead of short version.".freeze

          ##============================================================##
          ## Mapping from short prefixes to long prefixes
          ##============================================================##
          FA_PREFIX_MAP = {
            "fas"   => "fa-solid",
            "far"   => "fa-regular",
            "fal"   => "fa-light",
            "fat"   => "fa-thin",
            "fad"   => "fa-duotone fa-solid",
            "fadr"  => "fa-duotone fa-regular",
            "fadl"  => "fa-duotone fa-light",
            "fadt"  => "fa-duotone fa-thin",
            "fass"  => "fa-sharp fa-solid",
            "fasr"  => "fa-sharp fa-regular",
            "fasl"  => "fa-sharp fa-light",
            "fast"  => "fa-sharp fa-thin",
            "fasds" => "fa-sharp-duotone fa-solid",
            "fasdr" => "fa-sharp-duotone fa-regular",
            "fasdl" => "fa-sharp-duotone fa-light",
            "fasdt" => "fa-sharp-duotone fa-thin",
            "fab"   => "fa-brands"
          }.freeze

          def_node_matcher(:font_awesome_icon_call?, <<~PATTERN)
            (send nil? :font_awesome_icon $...)
          PATTERN

          def on_send(node)
            font_awesome_icon_call?(node) do |args|
              first_arg = args&.first
              return unless first_arg

              if first_arg.str_type?
                normalize_prefix(first_arg)
              elsif first_arg.dstr_type?
                ##============================================================##
                ## Interpolated strings like "fal fa-#{icon}"
                ##============================================================##
                first_arg.each_child_node(:str) {|part| normalize_prefix(part) }
              end
            end
          end

          private

          ##============================================================##
          ## The prefix is replaced within the source of the string, so
          ## its quotes and its escapes stay as written.
          ##============================================================##
          def normalize_prefix(node)
            FA_PREFIX_MAP.each do |short_prefix, long_prefix|
              pattern = /\b#{Regexp.escape(short_prefix)}\s+fa-/

              if node.source.match?(pattern)
                add_offense(node, :message => MSG) do |corrector|
                  corrector.replace(node, node.source.gsub(pattern, "#{long_prefix} fa-"))
                end

                ##============================================================##
                ## Once we've found a match, no need to check other prefixes
                ##============================================================##
                break
              end
            end
          end

        end
      end
    end
  end
end
