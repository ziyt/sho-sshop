from .models import User


def current_user(request):
    if not hasattr(request, 'shop_user'):
        request.shop_user = User.objects.select_related('role').filter(
            user_id=request.session.get('user_id')
        ).first()
    return request.shop_user


def shop_context(request):
    return {'shop_user': current_user(request)}
