require_relative 'spec_helper'

def float_from_hex string
  # pack and unpack can be used to reinterpret the same bytes as a different type,
  # allowing us to copy testcases right out of the RFC
  [string.to_i(16)].pack('Q>').unpack('G').first
end

describe "conversions" do
  {
    -1/0.0                    => RangeError,
    -9007199254740992         => '-9007199254740992',
    0                         => '0',
    0.000001                  => '0.000001',
    0/0.0                     => RangeError,
    1/0.0                     => RangeError,
    1e+21                     => '1e+21',
    9.999999999999997e+22     => '9.999999999999997e+22',
    9.999999999999997e-7      => '9.999999999999997e-7',
    9007199254740992          => '9007199254740992',
    9007199254740994          => '9007199254740994',
    9007199254740996          => '9007199254740996',
    999999999999999700000     => '999999999999999700000',
    999999999999999900000     => '999999999999999900000',
    333333333.33333329        => '333333333.3333333',
    -5e-324                   => '-5e-324',
    1.0000000000000001e+23    => '1.0000000000000001e+23',
    295147905179352830000     => '295147905179352830000',
    -1.7976931348623157e+308  => '-1.7976931348623157e+308',
    1.7976931348623157e+308   => '1.7976931348623157e+308',
    1e+23                     => '1e+23',
    5e-324                    => '5e-324',

    # Values from the RFC: https://www.rfc-editor.org/rfc/rfc8785.html#name-number-serialization-sample
    # Additional hex values can be added by reversing the operations in #float_from_hex, e.g.
    # [float].pack('G').unpack('Q>').first.to_s(16)
    '7fffffffffffffff'        => RangeError, # NaN
    '7ff0000000000000'        => RangeError, # Infinity
    '0000000000000000'        => '0', # Zero
    '8000000000000000'        => '0', # Negative zero
    '0000000000000001'        => '5e-324', # Smallest positive float
    '8000000000000001'        => '-5e-324', # Smallest negative (closest to zero) float
    '7fefffffffffffff'        => '1.7976931348623157e+308', # Largest positive float
    'ffefffffffffffff'        => '-1.7976931348623157e+308',# Largetst negative (furthest fron zero) float
    '4340000000000000'        => '9007199254740992',
    'c340000000000000'        => '-9007199254740992',
    '4430000000000000'        => '295147905179352830000',
    '44b52d02c7e14af5'        => '9.999999999999997e+22',
    '44b52d02c7e14af6'        => '1e+23',
    '44b52d02c7e14af7'        => '1.0000000000000001e+23',
    '444b1ae4d6e2ef4e'        => '999999999999999700000',
    '444b1ae4d6e2ef4f'        => '999999999999999900000',
    '444b1ae4d6e2ef50'        => '1e+21',
    '3eb0c6f7a0b5ed8c'        => '9.999999999999997e-7',
    '3eb0c6f7a0b5ed8d'        => '0.000001',
    '41b3de4355555553'        => '333333333.3333332',
    '41b3de4355555554'        => '333333333.33333325',
    '41b3de4355555555'        => '333333333.3333333',
    '41b3de4355555556'        => '333333333.3333334',
    '41b3de4355555557'        => '333333333.33333343',
    'becbf647612f3696'        => '-0.0000033333333333333333',
    '43143ff3c1cb0959'        => '1424953923781206.2',

    # Additional values that trigger various edge cases
    '4050a66666666666'        => '66.6', # %.15E turns this into 66.59999999999999
    '3fb9999999999998'        => '0.09999999999999998', # Calculating n using Math.log will lose precision
  }.each do |data, expected|
    if data.is_a?(String)
      data = float_from_hex(data)
    end
    if expected.is_a?(String)
      it "converts #{data} to #{expected}" do
        expect(data.to_json_c14n).to eq expected
      end
    else
      it "raises #{expected} for #{data}" do
        expect {data.to_json_c14n}.to raise_error(expected)
      end
    end
  end
end
