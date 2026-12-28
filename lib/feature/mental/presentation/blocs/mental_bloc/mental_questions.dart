part of 'mental_bloc.dart';

extension _MentalQuestions on MentalBloc {
  MentalQuestion _generateMathQuestion([int start = 1, int max = 10]) {
    int numberFirst = _random.nextInt(max) + start;
    int numberSecond = _random.nextInt(max) + start;
    int numberForPosition = _random.nextInt(3) + 1;
    int numberForType = _random.nextInt(3) + 1;

    switch (numberForType) {
      case 1:
        return _addition(
          numberFirst: numberFirst,
          numberSecond: numberSecond,
          start: start,
          max: max,
          numberForPosition: numberForPosition,
        );
      case 2:
        return _subtraction(
          numberFirst: numberFirst,
          numberSecond: numberSecond,
          start: start,
          max: max,
          numberForPosition: numberForPosition,
        );
      case 3:
        return _multiplication(
          numberFirst: numberFirst,
          numberSecond: numberSecond,
          start: start,
          max: max,
          numberForPosition: numberForPosition,
        );
      default:
        return _divition(
          numberFirst: numberFirst,
          numberSecond: numberSecond,
          start: start,
          max: max,
          numberForPosition: numberForPosition,
        );
    }
  }

  MentalQuestion _addition({
    required int numberFirst,
    required int numberSecond,
    required int start,
    required int max,
    required int numberForPosition,
  }) {
    int correct = numberFirst + numberSecond;

    switch (numberForPosition) {
      case 1:
        List<int> options = _createOptions(numberFirst, max, start);

        return MentalQuestion(
          questionText: '? + $numberSecond = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberFirst))
              .toList(),
        );
      case 2:
        List<int> options = _createOptions(numberSecond, max, start);

        return MentalQuestion(
          questionText: '$numberFirst + ? = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberSecond))
              .toList(),
        );
      default:
        List<int> options = _createOptions(correct, max, start);

        return MentalQuestion(
          questionText: '$numberFirst + $numberSecond = ?',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == correct))
              .toList(),
        );
    }
  }

  MentalQuestion _subtraction({
    required int numberFirst,
    required int numberSecond,
    required int start,
    required int max,
    required int numberForPosition,
  }) {
    int correct = numberFirst - numberSecond;

    switch (numberForPosition) {
      case 1:
        List<int> options = _createOptions(numberFirst, max, start);

        return MentalQuestion(
          questionText: '? - $numberSecond = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberFirst))
              .toList(),
        );
      case 2:
        List<int> options = _createOptions(numberSecond, max, start);

        return MentalQuestion(
          questionText: '$numberFirst - ? = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberSecond))
              .toList(),
        );
      default:
        List<int> options = _createOptions(correct, max, start);

        return MentalQuestion(
          questionText: '$numberFirst - $numberSecond = ?',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == correct))
              .toList(),
        );
    }
  }

  MentalQuestion _multiplication({
    required int numberFirst,
    required int numberSecond,
    required int start,
    required int max,
    required int numberForPosition,
  }) {
    int correct = numberFirst * numberSecond;

    switch (numberForPosition) {
      case 1:
        List<int> options = _createOptions(numberFirst, max, start);

        return MentalQuestion(
          questionText: '? • $numberSecond = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberFirst))
              .toList(),
        );
      case 2:
        List<int> options = _createOptions(numberSecond, max, start);

        return MentalQuestion(
          questionText: '$numberFirst • ? = $correct',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberSecond))
              .toList(),
        );
      default:
        List<int> options = _createOptions(correct, max, start);

        return MentalQuestion(
          questionText: '$numberFirst • $numberSecond = ?',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == correct))
              .toList(),
        );
    }
  }

  MentalQuestion _divition({
    required int numberFirst,
    required int numberSecond,
    required int start,
    required int max,
    required int numberForPosition,
  }) {
    double correct = numberFirst / numberSecond;

    while (correct - correct.floor() != 0) {
      numberFirst = _random.nextInt(max) + start;
      numberSecond = _random.nextInt(max) + start;

      correct = numberFirst / numberSecond;
    }

    switch (numberForPosition) {
      case 1:
        List<int> options = _createOptions(numberFirst, max, start);

        return MentalQuestion(
          questionText: '? : $numberSecond = ${correct.toInt()}',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberFirst))
              .toList(),
        );
      case 2:
        List<int> options = _createOptions(numberSecond, max, start);

        return MentalQuestion(
          questionText: '$numberFirst : ? = ${correct.toInt()}',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == numberSecond))
              .toList(),
        );
      default:
        List<int> options = _createOptions(correct.toInt(), max, start);

        return MentalQuestion(
          questionText: '$numberFirst : $numberSecond = ?',
          answers: options
              .map((element) => Answer(answerText: element.toString(), isCorrect: element == correct))
              .toList(),
        );
    }
  }

  List<int> _createOptions(int correct, int max, int start) {
    List<int> options = {correct}.toList();

    while (options.length < 4) {
      int wrong = correct + _random.nextInt(max) + start;

      if (wrong != correct && !options.contains(wrong) && wrong > 0) {
        options.add(wrong);
      }
    }

    options.shuffle();

    return options;
  }
}
