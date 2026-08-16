require_relative 'spec_helper'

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
    # These are representable doubles that need 17 significant digits; they
    # were previously mis-serialised (only 16 digits were emitted) and so had
    # been left commented out. They now round-trip correctly.
    -5e-324                   => '-5e-324',
    1.0000000000000001e+23    => '1.0000000000000001e+23',
    295147905179352830000     => '295147905179352830000',
    -1.7976931348623157e+308  => '-1.7976931348623157e+308',
    1.7976931348623157e+308   => '1.7976931348623157e+308',
    1e+23                     => '1e+23',
    5e-324                    => '5e-324',
    # Round-trip regressions: the canonical form must parse back to the same
    # double. "%.15E" produced '0.3' for 0.1 + 0.2, a different value.
    0.1 + 0.2                 => '0.30000000000000004',
    123456789012345680.0      => '123456789012345680',
  }.each do |data, expected|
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
