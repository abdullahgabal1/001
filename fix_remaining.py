import os

base_dir = r'c:\Users\abdul\Downloads\aqar_flutter_production\aqar_flutter\lib'

# 1. Fix app_router.dart
router_path = os.path.join(base_dir, 'core', 'router', 'app_router.dart')
with open(router_path, 'r', encoding='utf-8') as f:
    r_content = f.read()
r_content = r_content.replace("import '../features/", "import '../../features/")
with open(router_path, 'w', encoding='utf-8') as f:
    f.write(r_content)

# 2. Fix register_screen.dart
reg_path = os.path.join(base_dir, 'features', 'auth', 'screens', 'register_screen.dart')
with open(reg_path, 'r', encoding='utf-8') as f:
    reg_content = f.read()
reg_content = reg_content.replace(
    "context.go(AppRoutes.otp, queryParameters: {'email': _emailCtrl.text});",
    "context.go(Uri(path: AppRoutes.otp, queryParameters: {'email': _emailCtrl.text}).toString());"
)
with open(reg_path, 'w', encoding='utf-8') as f:
    f.write(reg_content)

# 3. Fix broker_register_screen.dart
breg_path = os.path.join(base_dir, 'features', 'auth', 'screens', 'broker_register_screen.dart')
with open(breg_path, 'r', encoding='utf-8') as f:
    breg_content = f.read()
breg_content = breg_content.replace(
    "context.go(AppRoutes.otp, queryParameters: {'email': _emailCtrl.text});",
    "context.go(Uri(path: AppRoutes.otp, queryParameters: {'email': _emailCtrl.text}).toString());"
)
with open(breg_path, 'w', encoding='utf-8') as f:
    f.write(breg_content)

# 4. Fix broker_leads_screen.dart
leads_path = os.path.join(base_dir, 'features', 'broker', 'screens', 'broker_leads_screen.dart')
with open(leads_path, 'r', encoding='utf-8') as f:
    leads_content = f.read()
leads_content = leads_content.replace(
    "const Text('Leads appear when users interact with your listings', style: TextStyle(fontSize: 13, color: AppColors.textHint, textAlign: TextAlign.center)),",
    "const Text('Leads appear when users interact with your listings', style: TextStyle(fontSize: 13, color: AppColors.textHint), textAlign: TextAlign.center),"
)
with open(leads_path, 'w', encoding='utf-8') as f:
    f.write(leads_content)

# 5. Fix app_theme.dart
theme_path = os.path.join(base_dir, 'core', 'theme', 'app_theme.dart')
with open(theme_path, 'r', encoding='utf-8') as f:
    theme_content = f.read()
theme_content = theme_content.replace("background: AppColors.background,", "")
theme_content = theme_content.replace("cardTheme: CardTheme(", "cardTheme: CardThemeData(")
with open(theme_path, 'w', encoding='utf-8') as f:
    f.write(theme_content)

# 6. Fix broker_dashboard_screen.dart unused local variable 'sub'
dash_path = os.path.join(base_dir, 'features', 'broker', 'screens', 'broker_dashboard_screen.dart')
with open(dash_path, 'r', encoding='utf-8') as f:
    dash_content = f.read()
dash_content = dash_content.replace("final sub = ", "")
with open(dash_path, 'w', encoding='utf-8') as f:
    f.write(dash_content)

# 7. Fix payment_screen.dart
payment_path = os.path.join(base_dir, 'features', 'payment', 'screens', 'payment_screen.dart')
with open(payment_path, 'r', encoding='utf-8') as f:
    payment_content = f.read()
payment_content = payment_content.replace(
    "Radio<String>(value: item.$1, groupValue: method, onChanged: (v) => ref.read(_paymentMethodProvider.notifier).state = v!, activeColor: AppColors.primary),",
    "// ignore: deprecated_member_use\n                  Radio<String>(value: item.$1, groupValue: method, onChanged: (v) => ref.read(_paymentMethodProvider.notifier).state = v!, activeColor: AppColors.primary),"
)
with open(payment_path, 'w', encoding='utf-8') as f:
    f.write(payment_content)

print("Fixes applied.")
