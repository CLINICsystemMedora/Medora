import 'package:flutter/material.dart';

import '../../../constant/app-color/app-color.dart';
import '../../../constant/images/app-images.dart';
import '../../../constant/text-styel/text-styell.dart';

class Logo extends StatelessWidget {
  final String titel;
  final String subtitel;
  const Logo({super.key, required this.titel, required this.subtitel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 50,),

        Center(
            child: Image.asset(AppAssets.logo)
        ),
        const SizedBox(height: 15,),
        Center(child: Text("HealthPal",style: TextStyles.regular22.copyWith(color: AppColor.gray1,),)),
        const SizedBox(height: 30,),
        Center(child: Text(titel,style: TextStyles.bold16.copyWith(color: Colors.black,),)),
        const SizedBox(height: 10,),
        Center(child: Text(subtitel,style: TextStyles.regular16.copyWith(color: AppColor.gray1,),)),



      ],
    );
  }
}
