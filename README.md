# Long Exam 1 - Facebook Replication Application

This Flutter application is a Facebook-style replication that uses the DummyJSON API for authentication, posts, and comments. The application follows a structured architecture using Models, Services, and Screens to separate data, logic, and user interface responsibilities.

## Models → Services → Screens Interaction

The application follows a simple flow:

**Models → Services → Screens**

Each layer has a specific responsibility in the application.

### 1. Models

The Models represent the structure of the data used by the application.

The project contains the following models:

- `user.dart` - stores authenticated user information such as user ID, username, email, name, profile image, access token, and refresh token.
- `post.dart` - represents post information such as post ID, user ID, body, likes, and dislikes.
- `comment.dart` - represents comments including the comment ID, post ID, comment body, likes, and user information.

Models receive JSON data from the API and convert it into Dart objects using `fromJson()`. They can also convert Dart objects back into JSON using `toJson()`.

Example flow:

`DummyJSON Response → Model.fromJson() → Dart Object`

### 2. Services

The Services are responsible for communicating with the DummyJSON API and handling application data.

The project contains:

- `user_service.dart`
  - Authenticates users using `/auth/login`.
  - Saves logged-in user information using `SharedPreferences`.
  - Checks whether a user is already logged in.
  - Retrieves saved user information.
  - Handles user logout.

- `post_service.dart`
  - Retrieves all posts from DummyJSON.
  - Retrieves posts based on a specific `userId` for the Profile screen.

- `comment_service.dart`
  - Retrieves comments based on a specific post ID.
  - Sends new comments using the DummyJSON API.

The services receive JSON responses from DummyJSON and use the corresponding Models to convert the received data into Dart objects.

Example:

`PostService → DummyJSON API → Post.fromJson() → List<Post>`

### 3. Screens

The Screens display the data to the user and interact with the Services when information is needed.

Examples include:

- `splash_screen.dart`
  - Uses `UserService` to check whether the user is already logged in.
  - Redirects the user to either the Login screen or Home screen.

- `login_screen.dart`
  - Gets the username and password entered by the user.
  - Sends the credentials to `UserService`.
  - Opens the Home screen after successful authentication.

- `newsfeed_screen.dart`
  - Uses `PostService` to retrieve posts.
  - Passes each Post object to the `PostCard` widget.

- `profile_screen.dart`
  - Gets the saved logged-in user from `UserService`.
  - Uses the user's ID with `PostService` to retrieve only that user's posts.

- `settings_screen.dart`
  - Allows the user to change application preferences such as Dark Mode.
  - Uses `UserService` to sign the user out.

- `post_card.dart`
  - Displays individual posts.
  - Allows the Like button to be clicked.
  - Uses `CommentService` to retrieve comments belonging to a specific post.
  - Allows the logged-in user to add a comment.

## Application Data Flow

The general interaction of the application is:

User Action  
↓  
Screen  
↓  
Service  
↓  
DummyJSON API / SharedPreferences  
↓  
Model  
↓  
Service  
↓  
Screen  
↓  
Updated User Interface

### Example: User Login

`LoginScreen → UserService → DummyJSON /auth/login → User Model → SharedPreferences → HomeScreen`

### Example: Loading Newsfeed Posts

`NewsFeedScreen → PostService → DummyJSON /posts → Post Model → PostCard`

### Example: Loading Profile Posts

`ProfileScreen → UserService → Get Saved User ID → PostService → /posts/user/{userId} → Post Model → ProfileScreen`

### Example: Loading Comments

`PostCard → CommentService → /comments/post/{postId} → CommentModel → PostCard`

This architecture helps keep the project organized because the Models manage data structures, the Services handle API and data operations, and the Screens focus mainly on displaying information and handling user interaction.

## Long Exam Enhancements

### Enhancement 1
- DummyJSON user authentication
- SharedPreferences for saving login information
- Splash screen for checking login status

### Enhancement 2
- Profile posts retrieved according to the logged-in user's ID
- Settings screen
- Dark Mode preference
- Sign Out functionality

### Enhancement 3
- Comments retrieved according to each post
- Clickable Like button
- Add Comment functionality

## API Used

DummyJSON  
https://dummyjson.com/