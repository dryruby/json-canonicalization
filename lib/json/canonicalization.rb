# -*- encoding: utf-8 -*-
# frozen_string_literal: true
$:.unshift(File.expand_path("../ld", __FILE__))
require 'json'

module JSON
  ##
  # `JSON::Canonicalization` generates canonical JSON output from Ruby objects
  module Canonicalization
    autoload :VERSION,            'json/ld/version'
  end
end

class Object
  # Default canonicalization output for Ruby objects
  # @return [String]
  def to_json_c14n
    ::JSON.generate(self)
  end
end

class Array
  def to_json_c14n
    '[' + self.map(&:to_json_c14n).join(',') + ']'
  end
end

class Numeric
  def to_json_c14n
    raise RangeError if self.is_a?(Float) && (self.nan? || self.infinite?)
    return "0" if self.zero?
    num = self
    if num < 0
      num, sign = -num, '-'
    end
    # Decompose into the shortest decimal digit sequence that round-trips,
    # per RFC 8785 §3.2.2.3 (ECMAScript Number-to-String). Float#to_s already
    # yields that shortest sequence; the previous "%.15E" gave only 16
    # significant digits and could not round-trip doubles that need 17
    # (e.g. 0.1 + 0.2). `decimal` is normalised to a single leading digit and
    # `exp_val` is the power of ten of that digit, matching the shape the
    # formatting below expects.
    rep = num.to_s
    if rep =~ /e/i
      mantissa, power = rep.split(/e/i)
      int_part, frac_part = mantissa.split('.')
      digits = int_part + frac_part.to_s
      exp_val = power.to_i
    else
      int_part, frac_part = rep.split('.')
      all_digits = int_part + frac_part.to_s
      first = (all_digits =~ /[1-9]/) || all_digits.length - 1
      exp_val = int_part.length - 1 - first
      digits = all_digits[first..]
    end
    digits = digits.sub(/0+\z/, '')
    digits = '0' if digits.empty?
    decimal = digits[0] + '.' + (digits.length > 1 ? digits[1..] : '0')
    exponential = exp_val > 0 ? ('+' + exp_val.to_s) : exp_val.to_s

    integral, fractional = decimal.split('.')
    fractional = fractional.sub(/0+$/, '')  # Remove trailing zeros

    if exp_val > 0 && exp_val < 21
      while exp_val > 0
        integral += fractional.to_s[0] || '0'
        fractional = fractional.to_s[1..-1]
        exp_val -= 1
      end
      exponential = nil
    elsif exp_val == 0
      exponential = nil
    elsif exp_val < 0 && exp_val > -7
      # Small numbers are shown as 0.etc with e-6 as lower limit
      fractional, integral, exponential = integral + fractional.to_s, '0', nil
      fractional = ("0" * (-exp_val - 1)) + fractional
    end

    fractional = nil if fractional.to_s.empty?
    sign.to_s + integral + (fractional ? ".#{fractional}" : '') + (exponential ? "e#{exponential}" : '')
  end
end

def encode_key(k)
  case k
  when String
    return k.encode(Encoding::UTF_16)
  end
  k
end

class Hash
  # Output JSON with keys sorted lexicographically
  # @return [String]
  def to_json_c14n
    "{" + self.
      keys.
      sort_by {|k| encode_key(k)}.
      map {|k| k.to_json_c14n + ':' + self[k].to_json_c14n}
      .join(',') +
    '}'
  end
end

class String
  # Output JSON with control characters escaped
  # @return [String]
  def to_json_c14n
    ::JSON.generate(self)
  end
end

class Symbol
  # Output JSON with control characters escaped
  # @return [String]
  def to_json_c14n
    ::JSON.generate(self)
  end
end
