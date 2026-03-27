// lib/data/datasources/post_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../core/constants/api_constants.dart';
import '../models/post_model.dart';

part 'post_remote_data_source.g.dart';

/// Remote data source for posts using Retrofit + Dio.
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class PostRemoteDataSource {
  factory PostRemoteDataSource(Dio dio, {String baseUrl}) =
      _PostRemoteDataSource;

  @GET(ApiConstants.postsEndpoint)
  Future<List<PostModel>> getPosts(
    @Query('_start') int start,
    @Query('_limit') int limit,
  );
}
