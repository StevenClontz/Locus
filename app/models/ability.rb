# Authorization rules (cancancan).
#
# Locus has no users yet, so everything is permitted. Replace this with real
# rules (e.g. admins manage their collections; private pages readable only by
# admins) when Users and Admins are ported from ScholarLattice.
class Ability
  include CanCan::Ability

  def initialize(_user = nil)
    can :manage, :all
  end
end
