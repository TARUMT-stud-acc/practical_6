import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});


  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  //variable
  double _loanAmount = 0.0;
  double _netIncome = 0.0;
  double _interestRate = 0.0;
  int _loanPeriod = 1;
  double _repaymentAmount = 0.0;
  String _repaymentOutput = '';
  final _years = [1, 2, 3, 4, 5, 6, 7, 8, 9];
  bool _hasGuarantor = false;
  int _cartType = 1; // 1=new car , 2 = used car

  //Controller
  final loanAmountCtrl = TextEditingController();
  final netIncomeCtrl = TextEditingController();
  final interestRateCtrl = TextEditingController();
  final _myFocusNode = FocusNode(); //focus on the field when page is load

  // Format Output
  final myCurrency = intl.NumberFormat('#,#0.00', 'ms_MY');

  // form key
  final _formKey = GlobalKey<FormState>();

  void myAlertDialog() {
    AlertDialog eligibilityAlertDialog = AlertDialog(
      title: const Text('Eligibility'),
      content: const Text('You are not eligible for this loan'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('OK'),
        ),
      ],
    );
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return eligibilityAlertDialog;
      },
    );




  }
  void _calculateRepayment() {
    _loanAmount = double.parse(
      loanAmountCtrl.text,
    ); // tryparse check if it is not null;
    _netIncome = double.parse(netIncomeCtrl.text);
    _interestRate = double.parse(interestRateCtrl.text);
    var interest = _loanAmount * _loanPeriod * (_interestRate / 100);
    _repaymentAmount = (_loanAmount * interest) / (_loanPeriod * 12);
    bool eligible = _netIncome * 0.3 >= _repaymentAmount;
    if (eligible || _hasGuarantor) {
      setState(() {
        _repaymentOutput =
        'Repayment Amount : '
            '${myCurrency.currencySymbol}'
            '${myCurrency.format(_repaymentAmount)}'
            '\n'
            'Eligibility : ${eligible ? 'Eligible' : 'Not Eligible'}';
      });
    } else {
      myAlertDialog();
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme
            .of(context)
            .colorScheme
            .inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Form(
        key: _formKey,

        child: Center(
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Loan Amount'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: loanAmountCtrl,
                focusNode: _myFocusNode,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter loan amount';
                  }
                  return null;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Net Income'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: netIncomeCtrl,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter net income';
                  }
                  return null;
                },
              ),
              DropdownButtonFormField(
                value: _loanPeriod,
                items: _years.map((int item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text('$item year(s)'),
                  );
                }).toList(),
                onChanged: (int? item) {
                  setState(() {
                    _loanPeriod = item!;
                  });
                },
                validator: (value) {
                  if (value == 0) {
                    return 'Please select an option';
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Select loan period (year)',
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Interest Rate'),
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                  signed: false,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                ],
                controller: interestRateCtrl,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter interest rate';
                  }

                  final rate = double.tryParse(value);
                  if (rate == null) {
                    return 'Enter a valid number';
                  }

                  if (_cartType == 1 && (rate < 2.5 || rate > 3.2)) {
                    return 'New car interest rate must be between 2.5% and 3.2%';
                  } else if (_cartType == 2 && (rate < 3.2 || rate > 4.45)) {
                    return 'Used car interest rate must be between 3.2% and 4.45%';
                  }
                  return null;
                },
              ),
              CheckboxListTile(
                value: _hasGuarantor,
                title: const Text('I have a guarantor'),
                onChanged: (value) {
                  setState(() {
                    _hasGuarantor = value!;
                  });
                },
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Car Type', textDirection: TextDirection.ltr),
              ),
              RadioListTile(
                title: const Text('New'),
                value: 1,
                groupValue: _cartType,
                onChanged: (value) {
                  setState(() {
                    _cartType = value!;
                  });
                },
              ),
              RadioListTile(
                title: const Text('Used'),
                value: 2,
                groupValue: _cartType,
                onChanged: (value) {
                  setState(() {
                    _cartType = value!;
                  });
                },
              ),
              Text(_repaymentOutput),
              ElevatedButton(onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _calculateRepayment();
                }
              },
                  child: Text('Calculate'))

            ],
          ),
        ),
      ),
    );// TODO: implement build
    throw UnimplementedError();
  }
}
