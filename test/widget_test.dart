import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamrofood/main.dart';

void main() {
  testWidgets('Waiter Terminal Login Screen renders correctly and has default values',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MyApp());

    expect(find.text('HamroFood'), findsOneWidget);
    expect(find.text('Waiter Terminal'), findsOneWidget);
    expect(find.text('Employee Code'), findsOneWidget);
    expect(find.text('WA-1024'), findsOneWidget);
    expect(find.text('Security PIN'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Full application flow: Login -> Dashboard -> Table Details -> Menu Selection -> Cart checkout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Render App (starts at LoginScreen)
    await tester.pumpWidget(const MyApp());

    // Enter a mock 4-digit PIN using custom keypad
    await tester.tap(find.text('1'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('4'));
    await tester.pump();

    // Click Sign In
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle(); // Wait for navigation transition

    // 2. Verify we are on the Dashboard Screen
    expect(find.text('HamroFood'), findsOneWidget);
    expect(find.text('Kitchen Updates'), findsOneWidget);
    expect(find.text('All Tables (6)'), findsOneWidget);
    expect(find.text('Available (2)'), findsOneWidget);

    // Verify grid tables are rendered
    expect(find.text('08'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    // 3. Navigate to Table 12 details screen by clicking Table 12 card
    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();

    // Verify Table Details Screen
    expect(find.text('Table 12'), findsOneWidget);
    expect(find.text('Active Orders'), findsOneWidget);
    expect(find.text('Chicken Thali Set'), findsOneWidget);
    expect(find.text('Current Total'), findsOneWidget);

    // Verify "Mark as Served" button for Chicken Thali Set
    expect(find.text('Mark as Served'), findsOneWidget);

    // Tap "Mark as Served"
    await tester.tap(find.text('Mark as Served'));
    await tester.pump();

    // Verify status changed: "Mark as Served" button is now gone, and it shows "Served"
    expect(find.text('Mark as Served'), findsNothing);

    // 4. Navigate to Menu Screen by tapping "Add Order"
    await tester.tap(find.text('Add Order'));
    await tester.pumpAndSettle();

    // Verify Menu Screen layout
    expect(find.text('Table 12'), findsOneWidget);
    expect(find.text('Search menu items...'), findsOneWidget);
    expect(find.text('Summer Fresh Salad'), findsOneWidget);
    expect(find.text('Signature Wagyu Burger'), findsOneWidget);

    // Add "Summer Fresh Salad" to order
    final addToOrderButtons = find.text('Add to Order');
    expect(addToOrderButtons, findsWidgets); // Should find multiple buttons
    
    // Tap the first "Add to Order" button (corresponds to Summer Fresh Salad)
    await tester.tap(addToOrderButtons.first);
    await tester.pump();

    // Expand the Bottom Sheet Cart drawer
    await tester.tap(find.text('Current Order'));
    await tester.pumpAndSettle();

    // Verify item is inside the cart drawer
    expect(find.text('Summer Fresh Salad'), findsWidgets);
    expect(find.text('Send to Kitchen'), findsOneWidget);

    // Send order to kitchen
    await tester.tap(find.text('Send to Kitchen'));
    await tester.pumpAndSettle();

    // 5. Verify we are back on the Table Details screen and the new item is listed
    expect(find.text('Table 12'), findsOneWidget);
    expect(find.text('Summer Fresh Salad'), findsOneWidget);

    // Tap Back to return to Dashboard
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Verify we are back on the Dashboard
    expect(find.text('Kitchen Updates'), findsOneWidget);
  });

  testWidgets('Active Orders screen rendering and state confirm transitions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Render App and bypass login
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('1'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // 2. Click Bottom Navigation Orders tab
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    // 3. Verify Active Orders screen loaded
    expect(find.text('Active Orders'), findsOneWidget);
    expect(find.text('Search Order # or Table #'), findsOneWidget);
    
    // Check order tickets exist
    expect(find.text('Table 12'), findsOneWidget);
    expect(find.text('Table 03'), findsOneWidget);
    expect(find.text('Table 08'), findsOneWidget);

    // Check specific items and actions
    expect(find.text('2x Momo Platter'), findsOneWidget);
    expect(find.text('Mark Served'), findsOneWidget); // under Table 03
    expect(find.text('Confirm Order'), findsOneWidget); // under Table 08

    // 4. Test "Confirm Order" action on Table 08 ticket
    await tester.tap(find.text('Confirm Order'));
    await tester.pump();

    // Verify "Confirm Order" button is replaced by progress timeline
    expect(find.text('Confirm Order'), findsNothing);
    expect(find.text('Preparing'), findsWidgets); // Timeline labels now showing

    // 5. Test "Mark Served" on Table 03 ready ticket
    await tester.tap(find.text('Mark Served'));
    await tester.pump();

    // Order Table 03 is now served and should not show under active orders
    expect(find.text('Table 03'), findsNothing);
  });
}
