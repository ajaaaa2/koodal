// test/bloc/post_bloc_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/data/models/post_model.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_event.dart';
import 'package:flutter_application_1/presentation/bloc/post/post_state.dart';

void main() {
  // Define a single timestamp to use in all tests
  final testTimestamp = DateTime.now();

  group('PostBloc', () {
    test('initial state is PostInitial', () {
      expect(PostBloc().state, PostInitial());
    });

    // --- FIX 2: Added 'wait' ---
    blocTest<PostBloc, PostState>(
      'emits [PostLoading, PostsLoaded] when LoadPostsEvent is added.',
      build: () => PostBloc(),
      act: (bloc) => bloc.add(LoadPostsEvent()),
      // Wait for the 500ms Future.delayed in the BLoC
      wait: const Duration(milliseconds: 500),
      expect: () => [
        isA<PostLoading>(),
        isA<PostsLoaded>(),
      ],
    );

    // --- FIX 3: Used 'testTimestamp' to make objects equal ---
    blocTest<PostBloc, PostState>(
      'optimistically updates like status when LikePostEvent is added.',
      build: () => PostBloc(),
      seed: () => PostsLoaded([
        PostModel(
          id: '1',
          userId: 'user1',
          username: 'Test User',
          content: 'Test content',
          timestamp: testTimestamp, // <-- Use variable
          likesCount: 10,
          isLiked: false,
        ),
      ]),
      act: (bloc) => bloc.add(const LikePostEvent('1')),
      expect: () {
        final expectedState = PostsLoaded([
          PostModel(
            id: '1',
            userId: 'user1',
            username: 'Test User',
            content: 'Test content',
            timestamp: testTimestamp, // <-- Use same variable
            likesCount: 11, // <-- Updated value
            isLiked: true, // <-- Updated value
          ),
        ]);
        
        return [expectedState];
      },
    );
  });
}