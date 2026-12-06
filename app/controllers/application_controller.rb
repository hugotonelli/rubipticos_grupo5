class ApplicationController < ActionController::Base
  include Authentication
  include JugadorActual
  # Lo mínimo que necesita la app (import maps). :modern dejaba afuera celulares sin actualizar.
  allow_browser versions: { safari: 16.4, chrome: 89, firefox: 108, opera: 75, ie: false }

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
