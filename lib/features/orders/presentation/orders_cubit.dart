import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/order.dart';
import '../../../core/services/supabase_service.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.isLoading = false,
    this.orders = const [],
    this.trackedOrder,
    this.errorMessage,
  });

  final bool isLoading;
  final List<OrderModel> orders;
  final OrderModel? trackedOrder;
  final String? errorMessage;

  OrdersState copyWith({
    bool? isLoading,
    List<OrderModel>? orders,
    OrderModel? Function()? trackedOrder,
    String? Function()? errorMessage,
  }) {
    return OrdersState(
      isLoading: isLoading ?? this.isLoading,
      orders: orders ?? this.orders,
      trackedOrder: trackedOrder != null ? trackedOrder() : this.trackedOrder,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, orders, trackedOrder, errorMessage];
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(const OrdersState());

  Future<void> loadMyOrders() async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final orders = await SupabaseService.instance.fetchMyOrders();
      emit(state.copyWith(isLoading: false, orders: orders));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => 'Could not load orders: $e',
        ),
      );
    }
  }

  Future<void> trackByToken(String publicToken) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final order =
          await SupabaseService.instance.fetchOrderByPublicToken(publicToken);
      if (order == null) {
        emit(
          state.copyWith(
            isLoading: false,
            trackedOrder: () => null,
            errorMessage: () => 'No order found for that tracking token.',
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, trackedOrder: () => order));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: () => 'Tracking lookup failed: $e',
        ),
      );
    }
  }
}
