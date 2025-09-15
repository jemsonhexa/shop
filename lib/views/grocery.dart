import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shopy/dummydata/categories.dart';

import 'package:shopy/model/grocery.dart';
import 'package:shopy/views/newitem_form.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key});

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  List<GroceryItem> groceryItems = [];

  @override
  void initState() {
    super.initState();
    loadItem();
  }

  //to fetch from db
  void loadItem() async {
    final url = Uri.https(
      "flutter1-3b7ce-default-rtdb.firebaseio.com",
      "shoplist.json",
    );

    final res = await http.get(url);
    print(res.body);
    final Map<String, dynamic> mapdata = json.decode(res.body);
    //we need to store the data in db to a list of grocry item model
    final List<GroceryItem> listdata = [];
    for (final list in mapdata.entries) {
      final category = categories.entries
          .firstWhere((cateItem) => cateItem.value.id == list.value['category'])
          .value; //where are looping through all the entries in category map and
      // checks every value if value has
      //title same as category we recieve from backend
      listdata.add(
        //ading data into a model we created
        GroceryItem(
          id: list.key, //id generaed from firebase automatically
          name: list.value['name'],
          quantity: list.value['quantity'],
          category:
              category, //here category is fetched from the data we added in db
        ),
      );
      setState(() {
        groceryItems = listdata;
      });
    }
  }

  void addItem() async {
    final newItem = await Navigator.push<GroceryItem>(
      context,
      MaterialPageRoute(builder: (ctx) => NewitemFormScreen()),
    );
  }

  void remove(GroceryItem item) {
    setState(() {
      groceryItems.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Center(child: Text("No Items"));
    if (groceryItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: groceryItems.length,
        itemBuilder: (context, index) => Dismissible(
          onDismissed: (direction) {
            remove(groceryItems[index]);
          },
          key: ValueKey(groceryItems[index].id),
          child: ListTile(
            title: Text(groceryItems[index].name),
            leading: Container(
              width: 10,
              height: 10,
              color: groceryItems[index].category.color,
            ),
            trailing: Text(groceryItems[index].quantity.toString()),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text("Your Groceries"),
        centerTitle: false,
        actions: [IconButton(onPressed: addItem, icon: Icon(Icons.add))],
      ),
      body: content,
    );
  }
}
