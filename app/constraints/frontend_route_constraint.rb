# Decides which requests belong to the React single-page app.
#
# Page navigations (clients asking for HTML, or for anything via */*, such as
# curl, link previewers and uptime monitors) outside Rails' own namespaces get
# the app shell. API calls, Rails internals and file requests (any path with an
# extension, e.g. a missing /assets/app.js) never do, so they 404 instead of
# returning HTML where a script or image was expected. Client-side routes
# therefore must not contain dots, the usual single-page-app convention.
class FrontendRouteConstraint
  EXCLUDED_PREFIXES = %w[/api /rails].freeze

  def matches?(request)
    page_navigation?(request) && EXCLUDED_PREFIXES.none? { |prefix| within?(request.path, prefix) }
  end

  private

  def page_navigation?(request)
    File.extname(request.path).empty? && (request.format.html? || request.format == Mime::ALL)
  end

  def within?(path, prefix)
    path == prefix || path.start_with?("#{prefix}/")
  end
end
