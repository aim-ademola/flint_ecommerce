import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';

class CustomerRegisterPage extends StatefulComponent {
  CustomerRegisterPage(this._props);

  final Map<String, dynamic> _props;
  final FormController form = useForm({
    'name': '',
    'email': '',
    'password': '',
    'shippingAddress': '',
  });

  String statusMessage = '';
  bool statusSuccess = false;

  Future<void> submit(Object event) async {
    FlintEvent.preventDefault(event);
    setState(() {
      statusMessage = '';
      statusSuccess = false;
      form.processing = true;
      form.clearErrors();
    });

    try {
      final payload = await CommerceApiClient.customerRegister(form.data);
      final token = payload['token']?.toString();
      final user = payload['user'];

      if (token != null && token.isNotEmpty) {
        customerSession.save(
          token: token,
          user: user is Map
              ? user.map((key, value) => MapEntry(key.toString(), value))
              : const {},
        );
      }

      setState(() {
        form.processing = false;
        form.wasSuccessful = true;
        statusSuccess = true;
        statusMessage = 'Account created successfully!';
      });

      navigation.assign('/customer/dashboard');
    } catch (error) {
      setState(() {
        form.processing = false;
        statusSuccess = false;
        statusMessage = _errorMessage(error);
        form.setErrors(error);
      });
    }
  }

  String _errorMessage(Object error) {
    if (error is Map) {
      final message = error['message']?.toString();
      if (message != null && message.isNotEmpty) return message;
      final errors = error['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) return firstError.first.toString();
        return firstError.toString();
      }
    }
    return 'Could not register account. Please check inputs.';
  }

  @override
  View build() {
    return Container(
      props: const {'role': 'main'},
      dartStyle: const DartStyle(
        minHeight: '100vh',
        display: Display.flex,
        alignItems: AlignItems.center,
        justifyContent: JustifyContent.center,
        padding: EdgeInsets.symmetric(horizontal: '24px', vertical: '48px'),
        background: '#f8fafc',
        color: '#0f172a',
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            width: '100%',
            maxWidth: '520px',
            padding: EdgeInsets.all('36px'),
            radius: '24px',
            background: '#ffffff',
            border: Border.all(color: '#e2e8f0'),
            shadow: '0 20px 25px -5px rgba(0, 0, 0, 0.05), 0 10px 10px -5px rgba(0, 0, 0, 0.04)',
          ),
          children: [
            Column(
              dartStyle: const DartStyle(
                alignItems: AlignItems.center,
                margin: EdgeInsets.only(bottom: '28px'),
              ),
              children: [
                Container(
                  dartStyle: const DartStyle(
                    width: '48px',
                    height: '48px',
                    radius: '14px',
                    background: '#e0e7ff',
                    display: Display.flex,
                    alignItems: AlignItems.center,
                    justifyContent: JustifyContent.center,
                    color: '#4f46e5',
                    margin: EdgeInsets.only(bottom: '16px'),
                  ),
                  children: [
                    Icon(Icons.userPlus, size: 24),
                  ],
                ),
                Text.h1(
                  'Create Account',
                  dartStyle: const DartStyle(
                    fontSize: '28px',
                    fontWeight: 800,
                    color: '#0f172a',
                    margin: EdgeInsets.only(bottom: '8px'),
                  ),
                ),
                Text.p(
                  'Register a customer profile for fast checkout',
                  dartStyle: const DartStyle(
                    fontSize: '15px',
                    color: '#64748b',
                    margin: EdgeInsets.all(0),
                  ),
                ),
              ],
            ),
            Form(
              onSubmit: submit,
              children: [
                if (statusMessage.isNotEmpty)
                  Container(
                    dartStyle: DartStyle(
                      padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
                      radius: '12px',
                      background: statusSuccess ? '#ecfdf5' : '#fef2f2',
                      border: Border.all(color: statusSuccess ? '#a7f3d0' : '#fecaca'),
                      margin: const EdgeInsets.only(bottom: '20px'),
                    ),
                    children: [
                      Text.p(
                        statusMessage,
                        dartStyle: DartStyle(
                          fontSize: '14px',
                          color: statusSuccess ? '#065f46' : '#991b1b',
                          margin: EdgeInsets.all(0),
                        ),
                      ),
                    ],
                  ),
                TextField(
                  label: 'Full Name',
                  name: 'name',
                  controller: form.controller('name'),
                  type: 'text',
                  placeholder: 'Jane Doe',
                  errors: form.errors,
                  dartStyle: const DartStyle(display: Display.grid, gap: '8px', margin: EdgeInsets.only(bottom: '18px')),
                  inputDartStyle: inputStyle,
                ),
                TextField(
                  label: 'Email address',
                  name: 'email',
                  controller: form.controller('email'),
                  type: 'email',
                  placeholder: 'jane@example.com',
                  errors: form.errors,
                  dartStyle: const DartStyle(display: Display.grid, gap: '8px', margin: EdgeInsets.only(bottom: '18px')),
                  inputDartStyle: inputStyle,
                ),
                TextField(
                  label: 'Password',
                  name: 'password',
                  controller: form.controller('password'),
                  type: 'password',
                  placeholder: 'Min. 6 characters',
                  errors: form.errors,
                  dartStyle: const DartStyle(display: Display.grid, gap: '8px', margin: EdgeInsets.only(bottom: '18px')),
                  inputDartStyle: inputStyle,
                ),
                TextField(
                  label: 'Shipping Address (Optional)',
                  name: 'shippingAddress',
                  controller: form.controller('shippingAddress'),
                  type: 'text',
                  placeholder: '123 Main St, City, Country',
                  errors: form.errors,
                  dartStyle: const DartStyle(display: Display.grid, gap: '8px', margin: EdgeInsets.only(bottom: '24px')),
                  inputDartStyle: inputStyle,
                ),
                Button(
                  child: form.processing ? 'Creating account...' : 'Create Account',
                  loading: form.processing,
                  variant: ButtonVariant.solid,
                  props: const {'type': 'submit'},
                  dartStyle: primaryButtonStyle,
                ),
              ],
            ),
            Container(
              dartStyle: const DartStyle(
                margin: EdgeInsets.only(top: '24px'),
                display: Display.flex,
                justifyContent: JustifyContent.center,
                gap: '8px',
              ),
              children: [
                Text.span(
                  "Already have an account?",
                  dartStyle: const DartStyle(color: '#475569', fontSize: '14px'),
                ),
                Link(
                  href: '/customer/login',
                  child: 'Sign In',
                  dartStyle: const DartStyle(color: '#4f46e5', fontSize: '14px', fontWeight: 700),
                ),
              ],
            ),
            Container(
              dartStyle: const DartStyle(
                margin: EdgeInsets.only(top: '16px'),
                display: Display.flex,
                justifyContent: JustifyContent.center,
              ),
              children: [
                Link(
                  href: '/store',
                  child: 'Back to Storefront',
                  dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', textDecoration: TextDecorationStyle.underline),
                  style: const {
                    'hover': {'color': '#4f46e5'},
                  },
                ),
              ],
            )
          ],
        ),
      ],
    );
  }

  DartStyle get inputStyle => const DartStyle(
        height: '48px',
        width: '100%',
        padding: EdgeInsets.symmetric(horizontal: '16px'),
        radius: '12px',
        border: Border.all(color: '#cbd5e1'),
        background: '#f8fafc',
        color: '#0f172a',
        fontSize: '15px',
      );

  DartStyle get primaryButtonStyle => const DartStyle(
        height: '48px',
        width: '100%',
        border: Border.all(color: 'transparent'),
        radius: '12px',
        background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
        color: Colors.white,
        fontWeight: 700,
        cursor: Cursor.pointer,
      );
}
