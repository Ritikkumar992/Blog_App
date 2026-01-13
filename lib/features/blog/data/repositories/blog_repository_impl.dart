import 'dart:io';
import 'package:blog_app/core/error/exceptions.dart';
import 'package:blog_app/core/error/failures.dart';
import 'package:blog_app/features/blog/data/datasources/blog_local_data_source.dart';
import 'package:blog_app/features/blog/data/datasources/blog_remote_data_source.dart';
import 'package:blog_app/features/blog/data/datasources/remoteApi/blog_api_data_source.dart';
import 'package:blog_app/features/blog/data/models/blog_model.dart';
import 'package:blog_app/core/common/entities/blog.dart';
import 'package:blog_app/features/blog/domain/repositories/blog_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/network/connection_checker.dart';

class BlogRepositoryImpl implements BlogRepository {
  final BlogRemoteDataSource blogRemoteDataSource;
  final BlogLocalDataSource blogLocalDataSource;
  final BlogApiDataSource blogApiDataSource;
  final ConnectionChecker connectionChecker;
  BlogRepositoryImpl(
    this.blogRemoteDataSource,
    this.blogLocalDataSource,
    this.blogApiDataSource,
    this.connectionChecker,
  );

  @override
  Future<Either<Failure, Blog>> uploadBlog({
    required File image,
    required String title,
    required String content,
    required String posterId,
    required List<String> topics,
  }) async
  {
    try {
      if (!await (connectionChecker.isConnected)) {
        return left(Failure(Constants.noConnectionErrorMessage));
      }
      BlogModel blogModel = BlogModel(
        id: const Uuid().v1(),
        posterId: posterId,
        title: title,
        content: content,
        imageUrl: '',
        topics: topics,
        updatedAt: DateTime.now(),
      );

      final imageUrl = await blogRemoteDataSource.uploadBlogImage(
        image: image,
        blog: blogModel,
      );

      blogModel = blogModel.copyWith(
        imageUrl: imageUrl,
      );

      final uploadedBlog = await blogRemoteDataSource.uploadBlog(blogModel);
      return right(uploadedBlog);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Blog>>> getAllBlogs() async {
    try {
      // 1️⃣ Always start with local data
      final localBlogs = blogLocalDataSource.loadBlogs();

      // 2️⃣ If offline → return local immediately
      if (!await connectionChecker.isConnected) {
        return right(localBlogs);
      }

      // 3️⃣ Online → fetch from all remote sources
      final apiBlogs = await blogApiDataSource.loadBlogs();
      final remoteBlogs = await blogRemoteDataSource.getAllBlogs();

      // 4️⃣ Merge all sources
      final mergedBlogs = _mergeBlogs(
        localBlogs,
        apiBlogs,
        remoteBlogs,
      );

      // 5️⃣ Save merged result to local DB
      blogLocalDataSource.uploadLocalBlogs(blogs: mergedBlogs);

      return right(mergedBlogs);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    }
  }
  List<BlogModel> _mergeBlogs(
      List<BlogModel> local,
      List<BlogModel> api,
      List<BlogModel> remote,
      )
  {
    final Map<String, BlogModel> blogMap = {};
    for (final blog in [...local, ...api, ...remote]) {
      blogMap[blog.id] = blog;
    }
    return blogMap.values.toList();
  }
}
