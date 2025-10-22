tenant_settings = {
  manage                   = true
  friendly_name            = "CDW"
  support_email            = "support@cdw.com"
  idle_session_lifetime    = 24
  maximum_session_lifetime = 72
}

prompt_settings = {
  manage                     = true
  universal_login_experience = "new"
}

attack_protection_settings = {
  manage = true

  brute_force_protection = {
    enabled      = true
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
    enabled                      = true
    method                       = "standard"
    shields                      = ["admin_notification", "block"]
    admin_notification_frequency = ["immediately"]
  }
}

branding_settings = {
  manage   = true
  logo_url = "https://webobjects2.cdw.com/is/image/CDW/c-dw23-logo-no-tag-88x48?$transparent$"
  colors = {
    primary         = "#_placeholder_color_"
    page_background = "#_placeholder_color_"
  }
}

email_provider_settings = {
  manage               = true
  name                 = "custom"
  default_from_address = "noreply@my-domain.com"
  enabled              = true
  credentials          = {}
}

email_templates_settings = {
  manage    = true
  templates = {}
}

guardian_settings = {
  manage  = true
  policy  = "never"
  email   = true
  otp     = true
  push = {
    enabled  = true
    provider = "guardian"
  }
  webauthn_platform = {
    enabled = true
  }
  webauthn_roaming = {
    enabled = true
  }
}

log_streams_settings = {
  manage = true
  streams = {
    "splunk_cribl" = {
      name   = "Cribl"
      type   = "splunk"
      status = "active"
      sink = {
        splunk_domain     = "default.main.dreamy-moore-3tztfx.cribl.cloud"
        splunk_token      = "<< Check with the Cribl/Splunk Team >>"
        splunk_port       = 20001
        splunk_tls_verify = true
      }
      filters = []
    }
  }
}

actions_settings = {
  manage = true
  actions = {
    "custom_email_provider_action" = {
      name    = "Custom Email Provider Action"
      runtime = "node18"
      deploy  = true
      code = <<-EOT
      /**
       * Handler to be executed while sending an email notification.
       *
       * @param {Event} event - Details about the user and the context in which they are logging in.
       * @param {CustomEmailProviderAPI} api - Methods and utilities to help change the behavior of sending a email notification.
       */
       exports.onExecuteCustomEmailProvider = async (event, api) => {
        // Code goes here
        console.log(event);
        return;
       };
      EOT

      supported_triggers = {
        id      = "custom-email-provider"
        version = "v1"
      }
    }
  }
}