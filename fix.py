import sys

def fix_file():
    with open('lib/screen/other_screens.dart', 'r', encoding='utf-8', errors='ignore') as f:
        lines = f.readlines()
        
    before = lines[:304]
    after = lines[323:]
    
    new_lines = """
// -------------------- PROFILE --------------------
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MaisonAppBar(title: 'PROFILE'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ProfileSection(
              title: 'Personal Info',
              items: [
                _ProfileField(label: 'Name', value: 'Jane Doe'),
                _ProfileField(label: 'Email', value: 'jane.doe@example.com'),
                _ProfileField(label: 'Phone', value: '+1 234 567 8900'),
              ],
            ),
            const SizedBox(height: 24),
            Text('Shipping Address', style: AppTextStyles.heading(size: 16)),
            const SizedBox(height: 16),
            const _AddressCard(
              label: 'HOME',
              name: 'Jane Doe',
              address: '123 Fashion Ave, Apt 4B',
              city: 'New York, NY 10001',
              phone: '+1 234 567 8900',
              isDefault: true,
            ),
            const SizedBox(height: 24),
            Text('Payment Methods', style: AppTextStyles.heading(size: 16)),
            const SizedBox(height: 16),
            const _PaymentCard(
              brand: 'Visa',
              last4: '4242',
              expiry: '12/25',
              isDefault: true,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showSignOutDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AppColors.gold)
                  ),
                ),
                child: Text('SIGN OUT', style: AppTextStyles.button(color: AppColors.gold, size: 12)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MaisonBottomNav(
        currentIndex: 3,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/category');
              break;
            case 2:
              Navigator.pushNamed(context, '/wishlist');
              break;
          }
        },
      ),
    );
  }
"""

    with open('lib/screen/other_screens.dart', 'w', encoding='utf-8') as f:
        f.writelines(before)
        f.write(new_lines)
        f.writelines(after)

if __name__ == '__main__':
    fix_file()
