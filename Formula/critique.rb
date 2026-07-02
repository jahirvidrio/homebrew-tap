require "json"

class Critique < Formula
  desc "TUI code review and diff viewer"
  homepage "https://github.com/remorses/critique"
  url "https://registry.npmjs.org/critique/-/critique-0.1.140.tgz"
  sha256 "80aa8ba0b5ccc4d16f44eeee74877ed26e0e850e6abf70718919789ec9925560"
  license "MIT"

  depends_on "bun"

  def install
    libexec.install Dir["*"]
    cd libexec do
      # bun 1.x resolves devDependencies even with --production, which fails
      # when a devDependency is absent from the npm registry (e.g. private packages).
      # Strip devDependencies from package.json before bun install.
      pkg = JSON.parse(File.read("package.json"))
      pkg.delete("devDependencies")
      File.write("package.json", JSON.generate(pkg))
      system formula_opt_bin("bun")/"bun", "install", "--production", "--no-progress"
    end
    (bin/"critique").write <<~SH
      #!/bin/bash
      set -e
      exec "#{formula_opt_bin("bun")}/bun" run "#{libexec}/dist/cli.js" "$@"
    SH
    chmod 0755, bin/"critique"
  end

  test do
    assert_match(/\d+\.\d+\.\d+/, shell_output("#{bin}/critique --version"))
  end
end
