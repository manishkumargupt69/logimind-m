class ArticleFilter {
  static Map<String, dynamic> fetchArticleCategories = {
    "sortOrder": "asc",
    "sortBy": "codeValue",
    "filters": {
      "codeType": "ArticleCategory",
    },
    "select": {
      "codeValue": true,
      "id": true,
    },
    "page": 1,
    "limit": 50,
  };

  static Map<String, dynamic> fetchArticleLocations = {
    "sortOrder": "asc",
    "sortBy": "codeValue",
    "filters": {
      "codeType": "ArticleLocation",
    },
    "select": {
      "codeValue": true,
      "id": true,
    },
    "page": 1,
    "limit": 50,
  };

  static Map<String, dynamic> fetchArticles = {
    "search": {
      "name": ""
    },
    "sortBy": "articleName",
    "sortOrder": "asc"
  };

  static Map<String, dynamic> fetchArticlesByCategory(String categoryId, {int limit = 100}) => {
    "sortOrder": "asc",
    "sortBy": "articleName",
    "filters": {
      "articleCategoryId": categoryId,
    },
    "select": {
      "articleName": true,
      "id": true,
    },
    "page": 1,
    "limit": limit,
  };
}
