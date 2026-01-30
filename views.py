from django.shortcuts import render
from rest_framework.response import Response
from rest_framework.decorators import api_view
from django.contrib.auth import authenticate
from .serializers import *
from .models import User
from .utils import generate_otp, send_otp_email, send_otp_sms   
from django.utils import timezone
from datetime import timedelta
from .models import VerificationCode
from wallet.utils import generate_wallet_id
from wallet.models import Wallet
# Create your views here.

@api_view(["POST"])
def register_step1(request):
    try:
        serializer = RegisterStep1Serializer(data=request.data)
        
        if serializer.is_valid():
            user = serializer.save()
            return Response({"message":"step1 ok", "username":user.username})
        return Response(serializer.errors, status=400)
    except Exception as e:
        return Response({"error": str(e)}, status=500)

@api_view(["POST"])
def register_step2(request):

    username = request.data.get("username")
    try:
        user = User.objects.get(username=username)
    except:
        return Response({"error":"user not found"}, status=404)
    
    user.dob = request.data.get("dob")
    user.gender = request.data.get("gender")
    user.save()

    return Response({"message": "step2 ok"})



@api_view(["POST"])
def register_step3(request):

    username = request.data.get("username")
    try:
        user =User.objects.get(username=username)
    except:
        return Response({"error":"user not found"}, status=404)

    user.first_name = request.data.get("first_name")
    user.last_name = request.data.get("last_name")
    user.save()

    return Response({"message":"step3 ok"})

@api_view(["POST"])
def register_password(request):
    username = request.data.get("username")
    try:
        user = User.objects.get(username=username)
    except:
        return Response({"error":"user not found"},status=404)

    user.set_password(request.data.get("password"))
    user.save()


    return Response({"message":"passwrod saved"})

@api_view(["POST"])
def send_otp(request):

    username = request.data.get("username")
    method = request.data.get("method","email")
    try:
        user = User.objects.get(username=username)
    except:
        return Response({"error":"user not found"}, status=404)
    if method not in ["email","phone"]:
        return Response({"error":"method must be 'email' or 'phone'"},status=404)
    code = generate_otp()
    expiry = timezone.now() + timedelta(minutes=5)

    VerificationCode.objects.create(
        user = user,
        code = code,
        method = method,
        expires_at = expiry
    )
    
    if method == "email":
        send_otp_email(user.email, code)
    if method == "phone":
        send_otp_sms(user.phone,code)

    return Response({"message":"otp sent"})

@api_view(["POST"])
def verify_otp(request):

    username = request.data.get("username")
    code = request.data.get("code")

    try:
        user = User.objects.get(username=username)
    except:
        return Response({"error":"user not found"},status=404)
    try:
        otp = user.verification_codes.get(code=code,is_used=False)
    except:
        return Response({"error":"invalid code"}, status=400)
    
    if otp.is_expired():
        return Response({"error":"code expired"}, status=400)

    otp.is_used = True
    otp.save()

    user.is_verified = True
    user.save()

    # Create wallet if it doesn't exist
    wallet, created = Wallet.objects.get_or_create(
        user=user,
        defaults={
            'wallet_id': generate_wallet_id(),
            'balance': 0.00,
            'currency': 'ZMW'
        }
    )

    return Response({
        "message": "account verified",
        "wallet_id": wallet.wallet_id
    })


@api_view(["POST"])
def login(request):
    """
    Login endpoint that authenticates user and checks device registration.
    If device is not registered, requires OTP verification.
    """
    identifier = request.data.get('identifier')
    password = request.data.get('password')
    device_name = request.data.get('device_name', 'Unknown Device')
    
    if not identifier or not password:
        return Response(
            {"error": "Identifier and password are required"},
            status=400
        )
    
    # Find user by identifier (username, email, or phone)
    try:
        found_user = None
        if '@' in identifier:
            # Try email
            found_user = User.objects.filter(email=identifier).first()
        elif identifier.isdigit() or identifier.startswith('+'):
            # Try phone
            found_user = User.objects.filter(phone=identifier).first()
        
        # If not found by email/phone, try username
        if not found_user:
            found_user = User.objects.filter(username=identifier).first()
        
        if not found_user:
            return Response(
                {"error": "Invalid credentials"},
                status=401
            )
    except Exception as e:
        return Response(
            {"error": "Invalid credentials"},
            status=401
        )
    
    # Authenticate user
    user = authenticate(username=found_user.username, password=password)
    
    if not user:
        return Response(
            {"error": "Invalid credentials"},
            status=401
        )
    
    if not user.is_active:
        return Response(
            {"error": "Account is inactive"},
            status=403
        )
    
    # Check if device is registered
    registered_device = getattr(user, 'registered_device_name', None)
    if registered_device == device_name:
        # Device is registered, allow login
        return Response({
            "message": "Login successful",
            "username": user.username,
            "requires_device_verification": False
        })
    else:
        # Device is not registered, require OTP verification
        # Determine which method to use (email or phone)
        method = 'email' if user.email else 'phone'
        
        # Generate and send OTP
        code = generate_otp()
        expiry = timezone.now() + timedelta(minutes=5)
        
        VerificationCode.objects.create(
            user=user,
            code=code,
            method=method,
            expires_at=expiry
        )
        
        # Send OTP
        if method == 'email' and user.email:
            send_otp_email(user.email, code)
        elif method == 'phone' and user.phone:
            send_otp_sms(user.phone, code)
        else:
            return Response(
                {"error": "No email or phone available for OTP verification"},
                status=400
            )
        
        return Response({
            "message": "Device verification required",
            "requires_device_verification": True,
            "method": method
        })


@api_view(["POST"])
def verify_device(request):
    """
    Verify device OTP and register the device for future logins.
    """
    identifier = request.data.get('identifier')
    code = request.data.get('code')
    device_name = request.data.get('device_name', 'Unknown Device')
    
    if not identifier or not code:
        return Response(
            {"error": "Identifier and code are required"},
            status=400
        )
    
    # Find user by identifier
    try:
        user = None
        if '@' in identifier:
            user = User.objects.filter(email=identifier).first()
        elif identifier.isdigit() or identifier.startswith('+'):
            user = User.objects.filter(phone=identifier).first()
        
        if not user:
            user = User.objects.filter(username=identifier).first()
        
        if not user:
            return Response(
                {"error": "User not found"},
                status=404
            )
    except Exception as e:
        return Response(
            {"error": "User not found"},
            status=404
        )
    
    # Verify OTP
    try:
        otp = user.verification_codes.filter(
            code=code,
            is_used=False
        ).order_by('-created_at').first()
        
        if not otp:
            return Response(
                {"error": "Invalid code"},
                status=400
            )
        
        if otp.is_expired():
            return Response(
                {"error": "Code expired"},
                status=400
            )
        
        # Mark OTP as used
        otp.is_used = True
        otp.save()
        
        # Register device
        if hasattr(user, 'registered_device_name'):
            user.registered_device_name = device_name
            user.save()
        
        return Response({
            "message": "Device verified and registered",
            "username": user.username
        })
        
    except Exception as e:
        return Response(
            {"error": "Invalid code"},
            status=400
        )