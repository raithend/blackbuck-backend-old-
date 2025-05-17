Rails.application.config.session_store :cookie_store, 
  key: '_blackbuck_session',
  expire_after: 30.days,
  secure: Rails.env.production?,
  httponly: true 