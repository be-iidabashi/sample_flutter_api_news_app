sealed class AsyncResult<T> {}

class AsyncResultLoading<T> extends AsyncResult<T>{}

class AsyncResultSuccess<T> extends AsyncResult<T>{
  final T data;
  AsyncResultSuccess(this.data);
}

class AsyncResultError<T> extends AsyncResult<T>{}
