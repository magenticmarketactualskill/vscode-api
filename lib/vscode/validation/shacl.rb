# typed: strict
# frozen_string_literal: true

module VSCode
  module Validation
    # SHACL-based validation for JSON-RPC-LD messages
    class SHACL
      extend T::Sig

      # @return [Hash] loaded SHACL shapes
      sig { returns(T::Hash[String, T.untyped]) }
      attr_reader :shapes

      sig { void }
      def initialize
        @shapes = T.let({}, T::Hash[String, T.untyped])
        load_shapes
      end

      # Validate request parameters against SHACL shape
      #
      # @param method_name [String] the method name
      # @param params [Hash] the parameters
      # @return [Hash] validation result with :valid and :errors keys
      sig { params(method_name: String, params: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped]) }
      def validate_params(method_name, params)
        shape = find_params_shape(method_name)

        return { valid: true, errors: [] } if shape.nil?

        validate_against_shape(params, shape)
      end

      # Validate response result against SHACL shape
      #
      # @param method_name [String] the method name
      # @param result [Hash] the result
      # @return [Hash] validation result with :valid and :errors keys
      sig { params(method_name: String, result: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped]) }
      def validate_result(method_name, result)
        shape = find_result_shape(method_name)

        return { valid: true, errors: [] } if shape.nil?

        validate_against_shape(result, shape)
      end

      # Load a SHACL shapes file
      #
      # @param file_path [String] path to the shapes file
      # @return [void]
      sig { params(file_path: String).void }
      def load_shapes_file(file_path)
        # TODO: Implement actual SHACL parsing
        # For now, this is a placeholder
        VSCode.logger.info("Loading SHACL shapes from: #{file_path}")
      end

      private

      sig { void }
      def load_shapes
        # Load default shapes from gem
        shapes_dir = File.expand_path("../../../shapes", __dir__)
        shapes_file = File.join(shapes_dir, "vscode-api.ttl")

        load_shapes_file(shapes_file) if File.exist?(shapes_file)
      end

      sig { params(method_name: String).returns(T.nilable(T::Hash[Symbol, T.untyped])) }
      def find_params_shape(method_name)
        # TODO: Implement shape lookup
        # For now, return nil to skip validation
        nil
      end

      sig { params(method_name: String).returns(T.nilable(T::Hash[Symbol, T.untyped])) }
      def find_result_shape(method_name)
        # TODO: Implement shape lookup
        # For now, return nil to skip validation
        nil
      end

      sig { params(data: T::Hash[Symbol, T.untyped], shape: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped]) }
      def validate_against_shape(data, shape)
        # TODO: Implement actual SHACL validation
        # For now, perform basic validation

        errors = []

        # Check required properties
        required_properties = shape[:required] || []
        required_properties.each do |prop|
          unless data.key?(prop)
            errors << "Missing required property: #{prop}"
          end
        end

        # Check property types
        properties = shape[:properties] || {}
        properties.each do |prop, prop_shape|
          next unless data.key?(prop)

          value = data[prop]
          expected_type = prop_shape[:type]

          next if expected_type.nil?

          unless valid_type?(value, expected_type)
            errors << "Invalid type for property #{prop}: expected #{expected_type}, got #{value.class}"
          end
        end

        {
          valid: errors.empty?,
          errors: errors
        }
      end

      sig { params(value: T.untyped, expected_type: String).returns(T::Boolean) }
      def valid_type?(value, expected_type)
        case expected_type
        when "string"
          value.is_a?(String)
        when "number", "integer"
          value.is_a?(Numeric)
        when "boolean"
          value.is_a?(TrueClass) || value.is_a?(FalseClass)
        when "array"
          value.is_a?(Array)
        when "object"
          value.is_a?(Hash)
        else
          true # Unknown type, skip validation
        end
      end
    end
  end
end
