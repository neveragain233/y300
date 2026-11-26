import 'package:yamibo_forum_client/yamibo_forum_client_contracts.dart';

const _code = 'message_channel_disabled';

Future<DataReadResult<D, C>> disabledMessageRead<D, C>() async =>
    const DataReadFailure(
      kind: DataReadFailureKind.unauthorized,
      code: _code,
      diagnosticMessage: _code,
    );

Future<DataCommandResult<T>> disabledMessageCommand<T>() async =>
    const DataCommandNotSent(
      DataCommandFailure(
        kind: DataCommandFailureKind.permissionDenied,
        retryPolicy: DataCommandRetryPolicy.never,
        code: _code,
        diagnosticMessage: _code,
      ),
    );
