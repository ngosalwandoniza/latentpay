from django.urls import path
from . import views

urlpatterns = [
    path("register/step1/", views.register_step1),
    path("register/step2/", views.register_step2),
    path("register/step3/", views.register_step3),
    path("register/password/", views.register_password),
    path("register/send-otp/", views.send_otp),
    path("register/verify-otp/", views.verify_otp),
    path("login/", views.login),
    path("login/verify-device/", views.verify_device),
]
