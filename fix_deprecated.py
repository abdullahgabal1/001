import os
import re

def replace_deprecated(dir_path):
    for root, dirs, files in os.walk(dir_path):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                # Replace .withOpacity(x) with .withValues(alpha: x)
                new_content = re.sub(r'\.withOpacity\(([^)]+)\)', r'.withValues(alpha: \1)', content)
                
                # Replace textScaleFactor usage in main.dart
                if 'textScaleFactor' in new_content:
                    new_content = new_content.replace(
                        'textScaler: TextScaler.linear(\n              MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.2),\n            )',
                        'textScaler: MediaQuery.textScalerOf(context).clamp(minScaleFactor: 0.8, maxScaleFactor: 1.2)'
                    )
                
                # Replace activeColor with activeThumbColor (or thumbColor)
                if 'activeColor' in new_content and ('Switch(' in new_content or 'Radio(' in new_content or 'CupertinoSwitch(' in new_content):
                    # I will leave activeColor for now to see what's actually there
                    pass

                if content != new_content:
                    with open(filepath, 'w', encoding='utf-8') as f:
                        f.write(new_content)
                    print(f"Updated {filepath}")

if __name__ == '__main__':
    replace_deprecated(r'c:\Users\abdul\Downloads\aqar_flutter_production\aqar_flutter\lib')
