import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shopy/dummydata/categories.dart';
import 'package:shopy/model/category.dart';
import 'package:shopy/model/grocery.dart';

class NewitemFormScreen extends StatefulWidget {
  const NewitemFormScreen({super.key});

  @override
  State<NewitemFormScreen> createState() => _NewitemFormScreenState();
}

class _NewitemFormScreenState extends State<NewitemFormScreen> {
  final formKey = GlobalKey<FormState>();
  var enterName = '';
  var enterQuantity = '';
  var enterCategory = categories[Categories.vegetables];

  Future<void> save() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      final url = Uri.https(
        "flutter1-3b7ce-default-rtdb.firebaseio.com",
        "shoplist.json",
      );
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "id": DateTime.now().toString(),
          "name": enterName,
          "quantity": int.parse(enterQuantity),
          "category": enterCategory?.id,
        }),
      );
      print(res.body);
      print(res.statusCode);

      if (!mounted) return;
      Navigator.of(context).pop();
      // Navigator.of(context).pop(
      //   GroceryItem(
      //     id: DateTime.now().toString(),
      //     name: enterName,
      //     quantity: int.parse(enterQuantity),
      //     category: enterCategory!,
      //   ),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Item")),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                maxLength: 20,
                // initialValue: "User",
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  label: Text("Name"),
                ),
                onSaved: (newValue) {
                  enterName = newValue!;
                },

                validator: (value) {
                  if (value == null ||
                      value.trim().length <= 1 ||
                      value.isEmpty) {
                    return 'Enter a valid name';
                  }
                  return null;
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextFormField(
                      maxLength: 100,
                      initialValue: "1",
                      decoration: InputDecoration(
                        alignLabelWithHint: true,
                        label: Text("Quantity"),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null ||
                            // value.trim().length > 1 ||
                            // value.trim().length <= 1 ||
                            int.tryParse(value)! <= 0 ||
                            value.isEmpty) {
                          return 'value shoild be btn 2 and 50';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        enterQuantity = newValue!;
                      },
                    ),
                  ),
                  Expanded(
                    child: DropdownButtonFormField(
                      initialValue: enterCategory,
                      items: [
                        for (final category
                            in categories.entries) //converts map to a list
                          DropdownMenuItem(
                            value: category
                                .value, //the values that should be available in dropdown
                            child: Row(
                              children: [
                                Container(
                                  color: category.value.color,
                                  width: 15,
                                  height: 15,
                                ),
                                SizedBox(width: 5),
                                Text(category.value.id),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          enterCategory = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      formKey.currentState!.reset();
                    },
                    child: Text("Reset"),
                  ),
                  ElevatedButton(onPressed: save, child: Text("Submit")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
