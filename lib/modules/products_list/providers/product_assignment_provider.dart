import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vestilo_app/models/either.dart';
import 'package:vestilo_app/services/product_assignment_service.dart';

class ProductAssignmentState {
  final List<ProductAssignment> assignments;
  final List<AvailableUser> availableUsers;
  final bool isLoading;
  final String? error;

  ProductAssignmentState({this.assignments = const [], this.availableUsers = const [], this.isLoading = false, this.error});

  ProductAssignmentState copyWith({List<ProductAssignment>? assignments, List<AvailableUser>? availableUsers, bool? isLoading, String? error}) {
    return ProductAssignmentState(
      assignments: assignments ?? this.assignments,
      availableUsers: availableUsers ?? this.availableUsers,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProductAssignmentNotifier extends Notifier<ProductAssignmentState> {
  @override
  ProductAssignmentState build() {
    return ProductAssignmentState();
  }

  Future<void> loadAssignments() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductAssignmentService.getProductAssignments();

    result.when(
      (error) => state = state.copyWith(isLoading: false, error: error.message),
      (assignments) => state = state.copyWith(isLoading: false, assignments: assignments),
    );
  }

  Future<void> loadAssignmentsByProduct(int productId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductAssignmentService.getProductAssignmentsByProduct(productId);

    result.when(
      (error) => state = state.copyWith(isLoading: false, error: error.message),
      (assignments) => state = state.copyWith(isLoading: false, assignments: assignments),
    );
  }

  Future<void> loadAvailableUsers() async {
    if (state.availableUsers.isNotEmpty) return;

    final result = await ProductAssignmentService.getAvailableUsers();

    result.when((error) => state = state.copyWith(error: error.message), (users) => state = state.copyWith(availableUsers: users));
  }

  Future<bool> assignProduct(int productId, int userId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductAssignmentService.createProductAssignment(productId, userId);

    return result.when(
      (error) {
        state = state.copyWith(isLoading: false, error: error.message);
        return false;
      },
      (assignment) {
        state = state.copyWith(isLoading: false, assignments: [...state.assignments, assignment]);
        return true;
      },
    );
  }

  Future<bool> removeAssignment(int assignmentId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await ProductAssignmentService.deleteProductAssignment(assignmentId);

    return result.when(
      (error) {
        state = state.copyWith(isLoading: false, error: error.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false, assignments: state.assignments.where((a) => a.id != assignmentId).toList());
        return true;
      },
    );
  }
}

final productAssignmentProvider = NotifierProvider<ProductAssignmentNotifier, ProductAssignmentState>(() {
  return ProductAssignmentNotifier();
});
