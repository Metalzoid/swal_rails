# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

require "rubocop/rake_task"

RuboCop::RakeTask.new

task default: %i[spec rubocop]

# ---------------------------------------------------------------------------
# npm companion package tasks
# ---------------------------------------------------------------------------
require "fileutils"
require "json"

NPM_JS_SRC  = "app/assets/javascripts/swal_rails"
NPM_JS_DEST = "npm"

def npm_sync_files
  require_relative "lib/swal_rails/version"

  Dir.glob("#{NPM_JS_SRC}/**/*.js").each do |src|
    rel  = src.sub("#{NPM_JS_SRC}/", "")
    dest = "#{NPM_JS_DEST}/#{rel}"
    FileUtils.mkdir_p(File.dirname(dest))
    FileUtils.cp(src, dest)
    puts "  synced #{rel}"
  end

  pkg_path = "#{NPM_JS_DEST}/package.json"
  # package.json holds non-ASCII (—): don't depend on the shell's locale.
  pkg = JSON.parse(File.read(pkg_path, encoding: "UTF-8"))
  pkg["version"] = SwalRails::VERSION
  File.write(pkg_path, "#{JSON.pretty_generate(pkg)}\n")
  puts "  version → #{SwalRails::VERSION}"
end

namespace :npm do
  desc "Sync JS files from #{NPM_JS_SRC}/ → #{NPM_JS_DEST}/ and bump version in package.json"
  task(:sync) { npm_sync_files }

  desc "Publish npm package to registry (runs npm:sync first)"
  task publish: :sync do
    Dir.chdir(NPM_JS_DEST) do
      system("npm publish --access public") || abort("npm publish failed")
    end
  end
end

# ---------------------------------------------------------------------------
# Vendored SweetAlert2
# ---------------------------------------------------------------------------
# Refreshes every file already under vendor/ from the npm tarball, so a bump
# can't leave one file behind (0.5.3 shipped a 11.26.24 themes/minimal.css).
SA2_VENDOR_ROOTS = %w[vendor/javascript/sweetalert2 vendor/stylesheets/sweetalert2].freeze

namespace :sweetalert2 do
  desc "Re-vendor SweetAlert2 from npm, e.g. rake sweetalert2:vendor[11.26.28] (default: latest)"
  task :vendor, [:version] do |_t, args|
    require "tmpdir"
    version = args[:version] || `npm view sweetalert2 version`.strip
    abort("no sweetalert2 version") if version.empty?

    Dir.mktmpdir do |tmp|
      fetched = system("npm", "pack", "--silent", "sweetalert2@#{version}", chdir: tmp, out: File::NULL) &&
                system("tar", "xzf", "sweetalert2-#{version}.tgz", chdir: tmp)
      abort("could not fetch sweetalert2@#{version}") unless fetched

      SA2_VENDOR_ROOTS.each do |root|
        Dir.glob("#{root}/**/*").select { |f| File.file?(f) }.each do |dest|
          rel = dest.delete_prefix("#{root}/")
          src = ["#{tmp}/package/dist/#{rel}", "#{tmp}/package/#{rel}"].find { |f| File.exist?(f) }
          abort("sweetalert2@#{version} has no #{rel}") unless src
          FileUtils.cp(src, dest)
        end
      end
    end

    path = "lib/swal_rails/version.rb"
    File.write(path, File.read(path).sub(/SWEETALERT2_VERSION = "[^"]*"/, %(SWEETALERT2_VERSION = "#{version}")))
    puts "  sweetalert2 → #{version}"
  end
end
