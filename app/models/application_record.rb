class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  # The attribute's value, falling back to the nearest ancestor that has one.
  def inherited(attribute)
    public_send(attribute).presence || parent&.inherited(attribute)
  end

  # Renders a Markdown attribute as HTML.
  def to_html(attribute)
    Kramdown::Document.new(public_send(attribute).to_s).to_html
  end
end
