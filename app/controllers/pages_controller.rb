class PagesController < ApplicationController
  allow_unauthenticated_access only: %i[ imprint privacy_policy ]

  def imprint
  end

  def privacy_policy
  end
end
