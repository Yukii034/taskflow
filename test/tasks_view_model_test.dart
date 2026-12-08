import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('muestra mensaje cuando falla la carga', () async {
    final model = TasksViewModel(FailingTaskRepository());
    await model.loadTasks();
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isEmpty, isFalse);
  });
}

class FailingTaskRepository extends FakeTaskRepository {
  FailingTaskRepository() : super([]);

  @override
  Future<List<Task>> getTasks() async {
    throw const TaskFailure('Revisa tu conexión a internet.');
  }
}
