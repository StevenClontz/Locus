class Users::MagicLinksController < Devise::MagicLinksController
  # Sign-in links are single-use, and some mail clients (e.g. Outlook) fetch
  # links with HEAD before the person clicks them; don't spend the link on that.
  def show
    return head(:ok) if request.head?

    super
  end
end
