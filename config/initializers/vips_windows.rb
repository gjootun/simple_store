# Windows only: let Ruby find the libvips DLLs (image resizing for Active Storage).
if Gem.win_platform?
  vips_bin = ENV.fetch("VIPS_BIN", "C:/vips/vips-dev-8.19/bin")
  if File.directory?(vips_bin)
    require "ruby_installer/runtime"
    RubyInstaller::Runtime.add_dll_directory(vips_bin)
    ENV["PATH"] = "#{vips_bin.tr('/', '\\')};#{ENV['PATH']}"
  end
end
