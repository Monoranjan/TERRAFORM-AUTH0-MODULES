


# --- Module Settings ---
# This one block controls the entire tenant module.
# To add a new setting (e.g., picture_url), you just add a new line here.
tenant_settings = {
  manage              = false
  friendly_name       = "My DEV Tenant (Managed by TF)"
  session_lifetime    = 24
  support_email       = "dev-support@mycompany.com"
  allowed_logout_urls = ["http://localhost:3000/logout"]
  # picture_url         = "https://my-company.com/logo.png" # Example if you wanted to add this
}

prompt_settings = {
  manage                       = false
  universal_login_experience = "new"
  identifier_first           = true
}

attack_protection_settings = {
  manage = true

  brute_force_protection = {
    enabled      = true
    mode         = "count_per_identifier_and_ip"
    max_attempts = 10
    shields      = ["block", "user_notification"]
  }

  suspicious_ip_throttling = {
    enabled = true
    shields = ["admin_notification", "block"]
    pre_login = {
      max_attempts = 100
      rate         = 864000
    }
  }

  breached_password_detection = {
    enabled = true
    method  = "standard"
    shields = ["admin_notification", "block"]
  }
}

# Auth0 branding
branding_settings = {
  manage   = true
  logo_url = "https://www.shutterstock.com/shutterstock/photos/2174926871/display_1500/stock-vector-circle-line-simple-design-logo-blue-format-jpg-png-eps-2174926871.jpg"
  colors = {
    primary         = "#1A53E0"
    page_background = "#F4F6F8"
  }
}

# email provider
email_provider_settings = {
  manage               = true
  name                 = "smtp"
  default_from_address = "noreply@my-dev-domain.com"
  enabled              = true

  credentials = {
    smtp_host = "smtp.mailtrap.io"
    smtp_port = 2525
    smtp_user = "your-smtp-user"
    smtp_pass = "your-smtp-password"
  }
}

# This map defines all the email templates we want to manage.
# The keys "welcome" and "reset" are just logical names.
email_templates_settings = {
  
  manage = true
  
  templates = {
    welcome = {
      template = "welcome_email"
      body     = "<html><body><h1>Welcome to My DEV App!</h1></body></html>"
      from     = "welcome@my-dev-domain.com"
      subject  = "Welcome to DEV"
      syntax   = "liquid"
      enabled  = true
    }

    reset = {
      template = "reset_email"
      body     = "<html><body><h1>Reset Your Password</h1><p>Click <a href=\"{{ url }}\">here</a> to reset.</p></body></html>"
      from     = "support@my-dev-domain.com"
      subject  = "DEV Password Reset"
      syntax   = "liquid"
      enabled  = true
      url_lifetime_in_seconds = 3600
    }
  }
}

resource_servers_settings = {
  manage = true
  
  # The 'servers' map lets you define as many APIs as you want.
  # "my_main_api" is just a logical name for Terraform.
  servers = {
    "my_main_api" = {
      name                 = "My Main API (Dev)"
      identifier           = "https://api.my-dev-company.com"
      signing_alg          = "RS256"
      allow_offline_access = true
      token_lifetime       = 7200 # 2 hours
      skip_consent_for_verifiable_first_party_clients = true
    }
    
    # You could add another API here if you wanted
    # "my_second_api" = {
    #   name       = "My Second API (Dev)"
    #   identifier = "https://api2.my-dev-company.com"
    #   ...
    # }
  }
}

log_streams_settings = {
  manage = true
  
  streams = {
    "dev_webhook" = {
      name   = "Dev HTTP Webhook"
      type   = "http"
      status = "active"
      
      sink = {
        http_endpoint       = "https://my-dev-webhook.site/logs"
        http_content_format = "JSONARRAY"
        http_content_type   = "application/json"
      }
      
      filters = [
        {
          type = "category"
          name = "auth.login.fail"
        },
        {
          type = "category"
          name = "auth.signup.fail"
        }
      ]
    }
  }
}

roles_settings = {
  
  manage = true
  
  # The 'roles' map lets you define as many roles as you want.
  # "admin" and "user" are just the logical keys for Terraform.
  roles = {
    "admin" = {
      name        = "Administrator"
      description = "Full access for system admins (DEV)"
    }
    
    "user" = {
      name        = "Standard User"
      description = "Standard read-only access for users (DEV)"
    }
  }
}

actions_settings = {
  
  manage = true
  
  # The 'actions' map lets you define as many actions as you want.
  actions = {
    "login_action" = {
      name = "Add-User-Metadata (Dev)"
      code = <<-EOT
        /**
         * Handler that will be called during the execution of a PostLogin flow.
         */
         exports.onExecutePostLogin = async (event, api) => {
           api.user.setAppMetadata('last_login_dev', new Date().toISOString());
         };
      EOT
      
      supported_triggers = {
        id      = "post-login"
        version = "v3"
      }

      runtime = "node18"
      deploy  = true # Deploys the action on apply
      
      secrets = [
        {
          name = "MY_DEV_SECRET"
          # Note: This secret will be stored in plain text
          # in your terraform.tfstate file.
          value = "s3cr3t-v@lue-for-dev"
        }
      ]
    }
    
    # You could add another action here
    # "another_action" = { ... }
  }
}

clients_settings = {
  
  manage = true
  
  # The 'clients' map defines your applications.
  clients = {
    "my_spa_app" = {
      name            = "My SPA Application (Dev)"
      description     = "Primary single-page application for Dev"
      app_type        = "spa"
      callbacks       = ["http://localhost:3000/callback"]
      allowed_origins = ["http://localhost:3000"]
      web_origins     = ["http://localhost:3000"]
      allowed_logout_urls = ["http://localhost:3000"]
      grant_types     = ["authorization_code", "refresh_token"]
      oidc_conformant = true
      is_first_party  = true
      
      jwt_configuration = {
        alg                 = "RS256"
        lifetime_in_seconds = 3600 # 1 hour
        secret_encoded      = false
      }
      
      refresh_token = {
        rotation_type   = "rotating"
        expiration_type = "expiring"
        token_lifetime  = 2592000 # 30 days
      }
    }

    "my_backend_m2m" = {
      name        = "My Backend M2M Client (Dev)"
      description = "Machine-to-machine client for backend services"
      app_type    = "non_interactive"
      grant_types = ["client_credentials"]
      
      # Example: Allow this M2M client to call the API we defined earlier
      # allowed_clients = [ module.my_resource_servers.auth0_resource_server.this["my_main_api"].client_id ] 
      # Note: To use module outputs like this, you'd need to define outputs in the resource server module.
    }
  }
}

guardian_settings = {
  manage = true
  policy = "all-applications" # Enforce MFA for all logins

  # Enable basic factors
  email         = true
  otp           = true
  recovery_code = true

  # Example: Enable Phone (using Auth0 provider)
  phone = {
    enabled       = true
    provider      = "auth0" # Use Auth0's built-in SMS/Voice
    message_types = ["sms"] # Allow SMS only
  }
  
  # Example: Enable WebAuthn Platform (like Windows Hello, Touch ID)
  webauthn_platform = {
     enabled = true
  }
  
  # Example: Enable WebAuthn Roaming (like YubiKeys)
  webauthn_roaming = {
     enabled = true
     user_verification = "preferred" # Ask for PIN/Biometric if key supports it
  }

  # Note: To enable Duo or Push, you would add their respective blocks here
  # duo = { ... }
  # push = { ... }
}