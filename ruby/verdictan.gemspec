Gem::Specification.new do |spec|
  spec.name = "verdictan"
  spec.version = "0.1.0"
  spec.authors = ["Verdictan"]
  spec.license = "MIT"
  spec.summary = "Verdictan gateway and control-plane API client"
  spec.homepage = "https://verdictan.com/docs/api/"
  spec.metadata = {
    "source_code_uri" => "https://github.com/verdictan/sdk/tree/main/ruby",
    "documentation_uri" => "https://verdictan.com/docs/api/",
    "bug_tracker_uri" => "https://github.com/verdictan/sdk/issues"
  }
  spec.files = ["verdictan.rb", "LICENSE"]
  spec.require_paths = ["."]
  spec.required_ruby_version = ">= 2.7"
end
