# z/OS: RubyGems tar headers must contain only permission bits.
#
# File.stat(...).mode includes z/OS high-order mode bits. RubyGems writes
# that value directly into the tar header, where it is truncated to a
# permission value such as 075 instead of 755, leaving files like
# bundler's exe/bundle execute-only.
begin
  require "rubygems/package"
rescue LoadError
end

if defined?(Gem::Package::TarHeader)
  module ZosTarHeaderMode
    def initialize(vals)
      if vals[:mode]
        vals = vals.dup
        vals[:mode] &= 0o7777
      end
      super(vals)
    end
  end

  unless Gem::Package::TarHeader.ancestors.include?(ZosTarHeaderMode)
    Gem::Package::TarHeader.prepend(ZosTarHeaderMode)
  end
end

# Propagate this patch to RubyGems setup processes used by
# `gem update --system`.
self_path = File.expand_path(__FILE__)
unless ENV["RUBYOPT"].to_s.include?(self_path)
  ENV["RUBYOPT"] = "-r#{self_path} #{ENV["RUBYOPT"]}".strip
end
