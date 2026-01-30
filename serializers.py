from rest_framework import serializers
from .models import User, VerificationCode

class RegisterStep1Serializer(serializers.Serializer):
    username = serializers.CharField(required=True, allow_blank=False, max_length=30)
    email = serializers.EmailField(required=False, allow_blank=True)
    phone = serializers.CharField(required=False, allow_blank=True)

    def validate(self, data):
        email = data.get("email")
        phone = data.get("phone")

        # Require at least ONE
        if not email and not phone:
            raise serializers.ValidationError(
                {"error": "Either email or phone number is required."}
            )

        return data

    def validate_username(self, value):
        if User.objects.filter(username=value).exists():
            raise serializers.ValidationError("Username already exists.")
        return value

    def validate_email(self, value):
        if value:
            if User.objects.filter(email=value).exists():
                raise serializers.ValidationError("Email already exists.")
        return value

    def validate_phone(self, value):
        if value:
            if User.objects.filter(phone=value).exists():
                raise serializers.ValidationError("Phone already exists.")
        return value

    def create(self, validated_data):
        # Create user with email/phone directly (OTP verification happens separately)
        return User.objects.create_user(
            username=validated_data["username"],
            email=validated_data.get("email", None),
            phone=validated_data.get("phone", None),
            first_name="",
            last_name="",
        )

class RegisterStep2Serializer(serializers.Serializer):
    dob = serializers.DateField()
    gender = serializers.ChoiceField(choices=["M","F"])
class RegisterStep3Serializer(serializers.Serializer):
    first_name = serializers.CharField()
    last_name = serializers.CharField()
class PasswordSerializers(serializers.Serializer):
    password = serializers.CharField(write_only=True)
    confirm_password= serializers.CharField(write_only=True)
class VerifyOtpSerializer(serializers.Serializer):
    code = serializers.CharField()

    


