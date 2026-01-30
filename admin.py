from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User, VerificationCode


@admin.register(User)
class CustomUserAdmin(UserAdmin):
    model = User
    list_display = (
        "id",
        "username",
        "email",
        "phone",
        "first_name",
        "last_name",
        "is_staff",
        "is_active",
        "is_verified",
    )
    list_filter = ("is_staff", "is_active", "is_verified")

    fieldsets = (
        (None, {"fields": ("username", "password")}),
        ("Personal Info", {"fields": ("first_name", "last_name", "email", 
        "phone",
        "dob", "gender", "profile_image")}),
        ("Verification", {"fields": ("is_verified",
         "phone_verified_at",
          "email_verified_at")}),
        ("Permissions", {"fields": ("is_active", "is_staff", "is_superuser", "groups", "user_permissions")}),
        ("Important dates", {"fields": ("last_login", "date_joined")}),
    )

    add_fieldsets = (
        (
            None,
            {
                "classes": ("wide",),
                "fields": (
                    "username",
                    "email",
                    "phone",
                    "first_name",
                    "last_name",
                    "password1",
                    "password2",
                    "is_active",
                    "is_staff",
                ),
            },
        ),
    )

    search_fields = ("username", "email", "phone"
    )
    ordering = ("id",)


@admin.register(VerificationCode)
class VerificationCodeAdmin(admin.ModelAdmin):
    list_display = ("user", "code", "method", "created_at", "expires_at", "is_used", "attempts")
    list_filter = ("method", "is_used")
    search_fields = ("user__username", "code")
