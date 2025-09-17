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
  late Future<List<GroceryItem>> loadedItems;

  @override
  void initState() {
    super.initState();
    loadedItems = loadItem();
  }

  //to fetch from db
  Future<List<GroceryItem>> loadItem() async {
    final url = Uri.https(
      "flutter1-3b7ce-default-rtdb.firebaseio.com",
      "shoplist.json",
    );

    final res = await http.get(url);

    // Check for bad status codes
    if (res.statusCode >= 400) {
      throw Exception('Failed to fetch');
    }

    // Firebase returns "null" if no data
    if (res.body == "null") {
      setState(() {
        isLoading = false;
        groceryItems = [];
      });
      return [];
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

    return listdata;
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Your Groceries"),
        centerTitle: false,
        actions: [IconButton(onPressed: addItem, icon: Icon(Icons.add))],
      ),
      body: FutureBuilder(
        future: loadedItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          //if it have error
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          if (snapshot.data!.isEmpty) {
            return Center(child: Text("No Items"));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) => Dismissible(
              onDismissed: (direction) {
                remove(snapshot.data![index]);
              },
              key: ValueKey(snapshot.data![index].id),
              child: ListTile(
                title: Text(snapshot.data![index].name),
                leading: Container(
                  width: 10,
                  height: 10,
                  color: snapshot.data![index].category.color,
                ),
                trailing: Text(snapshot.data![index].quantity.toString()),
              ),
            ),
          );
        },
      ),
    );
  }
}
