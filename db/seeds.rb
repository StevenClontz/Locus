# Demo data for development. Idempotent: run with `bin/rails db:seed`.
#
# Only runs in development: `db:prepare` seeds a freshly created database, and
# a production deploy must not get demo data.
return unless Rails.env.development?

conference = Collection.find_or_create_by!(title: "Joint Mathematics Workshop") do |c|
  c.short_title = "JMW"
  c.description = "An annual gathering of mathematicians and educators."
  c.subcollection_name = "Session"
  c.time_zone = "Central Time (US & Canada)"
  c.content = <<~MARKDOWN
    Welcome to the **Joint Mathematics Workshop**!

    Talks range from algebra to analysis, e.g. why $e^{i\\pi} + 1 = 0$.
  MARKDOWN
end

[
  [ "Algebra Session", "Algebra", "Groups, rings and fields." ],
  [ "Analysis Session", "Analysis", "Limits, series and measure." ]
].each_with_index do |(title, short_title, description), i|
  Collection.find_or_create_by!(title: title, ancestry: "/#{conference.id}/") do |c|
    c.short_title = short_title
    c.description = description
    c.order = i + 1
  end
end

[
  [ "About", "public", "The workshop has met every summer since 2010." ],
  [ "Travel", "public", "## Getting here\n\nThe nearest airport is 20 minutes away." ],
  [ "Speaker Info", "unlisted", "Talks are 25 minutes with 5 minutes for questions." ],
  [ "Organizer Notes", "private", "- [ ] Book rooms\n- [ ] Order coffee" ]
].each_with_index do |(title, visibility, content), i|
  conference.pages.find_or_create_by!(title: title) do |p|
    p.visibility = visibility
    p.content = content
    p.order = i + 1
  end
end
