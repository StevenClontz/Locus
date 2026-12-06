namespace :users do
  desc "Make a user a site admin, creating the account if needed: bin/rails users:make_admin[email]"
  task :make_admin, [ :email ] => :environment do |_task, args|
    abort "Usage: bin/rails users:make_admin[email]" if args[:email].blank?
    user = User.find_or_initialize_by(email: args[:email].strip.downcase)
    user.update!(site_admin: true)
    puts "#{user.email} is now a site admin."
  end

  desc "Remove site admin from a user: bin/rails users:revoke_admin[email]"
  task :revoke_admin, [ :email ] => :environment do |_task, args|
    abort "Usage: bin/rails users:revoke_admin[email]" if args[:email].blank?
    user = User.find_by(email: args[:email].strip.downcase) or abort "No user with email #{args[:email]}."
    user.update!(site_admin: false)
    puts "#{user.email} is no longer a site admin."
  end
end
