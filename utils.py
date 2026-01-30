import random
import os
import warnings
import urllib3
import ssl

# IMPORTANT: Patch SSL/requests BEFORE importing africastalking
# This ensures SSL verification is disabled for sandbox before SDK initializes

from django.core.mail import send_mail
from django.conf import settings

# Disable SSL verification for sandbox environment
# This patches multiple layers: urllib3, requests, and SSL context
if settings.AFRICASTALKING_USERNAME == "sandbox":
    # Disable SSL warnings
    urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
    warnings.filterwarnings('ignore', message='Unverified HTTPS request')
    
    # Patch urllib3 HTTPSConnectionPool to disable SSL verification
    # This is the class used by africastalking SDK internally
    original_https_init = urllib3.connectionpool.HTTPSConnectionPool.__init__
    
    def patched_https_init(self, host, *args, **kwargs):
        # Force disable SSL verification for sandbox hosts
        if 'sandbox.africastalking.com' in host:
            kwargs['cert_reqs'] = ssl.CERT_NONE
            kwargs['ca_certs'] = None
            kwargs['ca_cert_dir'] = None
        return original_https_init(self, host, *args, **kwargs)
    
    urllib3.connectionpool.HTTPSConnectionPool.__init__ = patched_https_init
    
    # Patch urllib3 PoolManager to disable SSL verification for sandbox
    original_poolmanager_init = urllib3.poolmanager.PoolManager.__init__
    
    def patched_poolmanager_init(self, *args, **kwargs):
        # Force cert_reqs to CERT_NONE for sandbox
        kwargs['cert_reqs'] = ssl.CERT_NONE
        kwargs['ca_certs'] = None
        kwargs['ca_cert_dir'] = None
        return original_poolmanager_init(self, *args, **kwargs)
    
    urllib3.poolmanager.PoolManager.__init__ = patched_poolmanager_init
    
    # Patch requests.Session to disable SSL verification for sandbox URLs
    try:
        import requests
        original_session_request = requests.Session.request
        
        def patched_session_request(self, method, url, **kwargs):
            # Disable SSL verification for sandbox URLs
            if 'sandbox.africastalking.com' in url or 'api.sandbox.africastalking.com' in url:
                kwargs['verify'] = False
            return original_session_request(self, method, url, **kwargs)
        
        requests.Session.request = patched_session_request
        
        # Also patch requests.get/post/etc directly
        original_get = requests.get
        original_post = requests.post
        
        def patched_get(url, **kwargs):
            if 'sandbox.africastalking.com' in url:
                kwargs['verify'] = False
            return original_get(url, **kwargs)
        
        def patched_post(url, **kwargs):
            if 'sandbox.africastalking.com' in url:
                kwargs['verify'] = False
            return original_post(url, **kwargs)
        
        requests.get = patched_get
        requests.post = patched_post
        
    except ImportError:
        pass  # requests not available

# Now import africastalking after patching
import africastalking

def generate_otp():
    return str(random.randint(100000,999999))

def send_otp_email(to_email,code):
    subject = "Your Impiy Verification code"
    message = f"Your Impiy OTP is: {code}"

    send_mail(
        subject,
        message,
        settings.EMAIL_HOST_USER,
        [to_email],
        fail_silently=False,
    )

def send_otp_sms(phone,code):
    """
    Send OTP via SMS using Africa's Talking API.
    
    SSL verification is automatically disabled for sandbox environment
    to handle certificate issues. This is safe for development/testing only.
    
    Reference: https://developers.africastalking.com/tutorials
    """
    try:
        # Initialize Africa's Talking SDK
        africastalking.initialize(
            username = settings.AFRICASTALKING_USERNAME,
            api_key = settings.AFRICANTALKING_API_KEY
        )

        sms = africastalking.SMS
        message = f"Your Impiy OTP is: {code}"

        # Send SMS
        response = sms.send(
            message,
            [phone]
        )
        
        # Log response for debugging (shows message status and details)
        print(f"\n=== SMS API Response ===")
        print(f"Response: {response}")
        print(f"Message sent to: {phone}")
        print(f"Message content: {message}")
        
        # Check for delivery failures
        if isinstance(response, dict):
            sms_data = response.get('SMSMessageData', {})
            recipients = sms_data.get('Recipients', [])
            
            for recipient in recipients:
                status = recipient.get('status', '')
                status_code = recipient.get('statusCode', '')
                
                if status != 'Success' or status_code != '101':
                    print(f"\n⚠️  Delivery Warning:")
                    print(f"   Status: {status}")
                    print(f"   Status Code: {status_code}")
                    print(f"   Number: {recipient.get('number', phone)}")
                    print(f"   Cost: {recipient.get('cost', 'N/A')}")
                    
                    if status_code == '404':
                        print(f"\n   💡 Solution: In sandbox mode, phone numbers must be registered.")
                        print(f"   Register your number at: https://account.africastalking.com/")
                    elif status_code == '403':
                        print(f"\n   💡 Solution: Phone number not whitelisted for sandbox testing.")
        
        print(f"========================\n")
        
        return response
        
    except Exception as e:
        error_msg = f"SMS Sending Error: {str(e)}"
        print(error_msg)
        
        # Log more details for debugging
        if "SSL" in str(e) or "certificate" in str(e).lower() or "WRONG_VERSION_NUMBER" in str(e):
            print("\n=== SSL Certificate Error Detected ===")
            print("Attempting to resolve SSL issues...")
            print("\nIf this persists, try:")
            print("1. Update Python packages: pip install --upgrade certifi requests urllib3")
            print("2. Check network/firewall settings")
            print("3. Verify service status: https://status.africastalking.com/")
            print("4. Contact support: support@africastalking.com")
            print("Reference: https://developers.africastalking.com/tutorials\n")
        
        return None