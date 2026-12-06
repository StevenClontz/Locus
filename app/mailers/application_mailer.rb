class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "Locus <no-reply@joyfulmath.org>")
  layout "mailer"
end
