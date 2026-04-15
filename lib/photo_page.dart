import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

enum PhotoType { dog, landscapes }

class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key});

  @override
  State<StatefulWidget> createState() => _PhotoPageState();
  

  
}

class _PhotoPageState extends State<PhotoPage> {
  String? _imageURL;
  bool _isLoading = false;
  String? _errorMessage;
  PhotoType _animalType = PhotoType.dog;

  Future<void> _fetchPhoto() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _imageURL = null;
    });
    try {
      String url;
      http.Response resresponse;

      if (_animalType == PhotoType.dog) {
        url = "https://dog.ceo/api/breeds/image/random";
        resresponse = await http.get(Uri.parse(url));
        Map<String, dynamic> data = jsonDecode(
          resresponse.body
        );
        _imageURL = data['message'];
      } else {
        final random = DateTime.now().millisecondsSinceEpoch;
        _imageURL = 'https://picsum.photo/seed/$random/800/800';
      }
    } catch (e) {
      _errorMessage = 'Не удалось загрузить фото. \тПроверьте подключение к интеренету';
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Фото дня'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20,),
          _buildAnimalToggle(),
          const SizedBox(height: 20,),
          _buildContent(),
          const SizedBox(height: 20,),
          _buildButton(),
          const SizedBox(height: 20,),
        ],
      ),
    );
  }

  Widget _buildAnimalToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('🐶 Собака'), 
          selected: _animalType == PhotoType.dog,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _animalType = PhotoType.dog;
                _imageURL = null;
                _errorMessage = null;
              });
            }
          },
        ),
        const SizedBox(width: 12,),
        ChoiceChip(
          label: const Text('🌆 Пейзаж'), 
          selected: _animalType == PhotoType.landscapes,
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _animalType = PhotoType.landscapes;
                _imageURL = null;
                _errorMessage = null;
              });
            }
          },
        )
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.red,
              ),
            ),
          ),
        )
      );
    }

    if (_imageURL != null) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              _imageURL!,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        )
      );
    }

    return const Expanded(
      child: Center(
        child: Text(
          'Нажмите кнопку \nчтобы загрузить фото',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey
          ), 
        ),
      )
    );
  }

  Widget _buildButton() {
    String label = _animalType == PhotoType.dog ? '🐶 Новая собака' : '🌆 Новый пейзаж';

    return ElevatedButton(
      onPressed: _isLoading ? null : _fetchPhoto, 
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16),
        ),
      )
    );
  }
}