import 'package:flutter/material.dart';

class NotificationsScreen
    extends
        StatelessWidget {
  const NotificationsScreen({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final notifications = [
      {
        'title': 'Hoş geldin!',
        'body': 'Yeni ilanlar seni bekliyor.',
      },
      {
        'title': 'Favoriler',
        'body': 'Favorilerine yeni ürünler eklendi.',
      },
      {
        'title': 'İpucu',
        'body': 'Ürün ekleyerek daha fazla görünür ol.',
      },
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(
        16,
      ),
      itemCount: notifications.length,
      separatorBuilder:
          (
            _,
            __,
          ) => const SizedBox(
            height: 12,
          ),
      itemBuilder:
          (
            context,
            index,
          ) {
            final item = notifications[index];
            return Card(
              child: ListTile(
                leading: const Icon(
                  Icons.notifications,
                ),
                title: Text(
                  item['title']!,
                ),
                subtitle: Text(
                  item['body']!,
                ),
              ),
            );
          },
    );
  }
}
