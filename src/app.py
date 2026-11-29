def somar(a, b):
    return a + b


def dividir(a, b):
    if b == 0:
        raise ValueError("Divisao por zero nao permitida")
    return a / b


if __name__ == "__main__":
    print(somar(10, 5))
    print(dividir(10, 2))
