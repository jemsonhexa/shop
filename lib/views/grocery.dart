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
  bool isLoading = true;
  String? error;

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

    try {
      final res = await http.get(url);

      // Check for bad status codes
      if (res.statusCode >= 400) {
        setState(() {
          error = "Sorry, an error occurred. Please try again.";
          isLoading = false;
        });
        return;
      }

      // Firebase returns "null" if no data
      if (res.body == "null") {
        setState(() {
          isLoading = false;
          groceryItems = [];
        });
        return;
      }

      final Map<String, dynamic> mapdata = json.decode(res.body);

      final List<GroceryItem> listdata = [];
      for (final entry in mapdata.entries) {
        final category = categories.entries
            .firstWhere(
              (cateItem) => cateItem.value.id == entry.value['category'],
            )
            .value;

        listdata.add(
          GroceryItem(
            id: entry.key, // Firebase auto ID
            name: entry.value['name'],
            quantity: entry.value['quantity'],
            category: category,
          ),
        );
      }

      setState(() {
        groceryItems = listdata;
        isLoading = false;
      });
    } catch (err) {
      setState(() {
        error = "Something went wrong. Please try again later.";
        isLoading = false;
      });
    }
  }

  void addItem() async {
    final newItem = await Navigator.push<GroceryItem>(
      context,
      MaterialPageRoute(builder: (ctx) => NewitemFormScreen()),
    );

    if (newItem == null) {
      return;
    }
    //the item return while poping in new data form is added to list so that we dont neeed to send req again to get newly added item
    setState(() {
      groceryItems.add(newItem);
    });
  }

  void remove(GroceryItem item) async {
    final index = groceryItems.indexOf(item);
    setState(() {
      groceryItems.remove(item);
    });
    //delete url
    final url = Uri.https(
      "flutter1-3b7ce-default-rtdb.firebaseio.com",
      "shoplist/${item.id}.json",
    );

    //here dont need to await because item can be delete in bg
    final res = await http.delete(url);
    if (res.statusCode >= 400) {
      setState(() {
        groceryItems.insert(index, item);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Center(child: Text("No Items"));
    if (isLoading) {
      content = Center(child: CircularProgressIndicator());
    }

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
    if (error != null) {
      content = Center(child: Text(error!));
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
