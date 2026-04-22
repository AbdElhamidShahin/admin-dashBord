class AppConstants {
  // Supabase
  static const supabaseUrl = 'https://oavjmvbwyrkixfnlzmcg.supabase.co';
  static const supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9hdmptdmJ3eXJraXhmbmx6bWNnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4NzY4MDMsImV4cCI6MjA3ODQ1MjgwM30.AssSZLJLLC7X_DmkynMhkjy1Hrq--A82pol5YvE5wbs';

  // Storage buckets
  static const String citiesBucket = 'cities';
  static const String hotelsBucket = 'hotels';
  static const String roomsBucket = 'rooms';

  // Table names
  static const String citiesTable = 'cities';
  static const String hotelsTable = 'hotels';
  static const String roomsTable = 'rooms';
  static const String usersTable = 'users';
  static const String bookingsTable = 'bookings';

  // Routes
  static const String loginRoute = '/login';
  static const String dashboardRoute = '/dashboard';
  static const String citiesRoute = '/cities';
  static const String hotelsRoute = '/hotels';
  static const String roomsRoute = '/rooms';
  static const String usersRoute = '/users';
  static const String bookingsRoute = '/bookings';
}
