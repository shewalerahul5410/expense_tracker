
import 'package:expanse_project/models/expense_model.dart';
import 'package:pocketbase/pocketbase.dart';

class ApiService {

  final PocketBase  pb = PocketBase('http://127.0.0.1:8090');

  // fetch all data from the database
  Future<List<ExpenseModel>> getExpenses() async {
    final records = await pb.collection('expenses').getFullList(
          sort: '-date',
        );
    return records.map((e) {
      return ExpenseModel.fromMap(e.data, id: e.id);
    }).toList();
  }

  // add data in database
  Future<void> addExpenses(ExpenseModel expense) async {
    await pb.collection('expenses').create(
          body: expense.toMap(),
        );
  }

  // update data using the id
  Future<void> updateExpense(String id, ExpenseModel expense) async {
    await pb.collection('expenses').update(
          id,
          body: expense.toMap(),
        );
  }

// delete data using the id
Future<void> deleteExpense(String id) async
{
  await pb.collection('expenses').delete(id);
}
}