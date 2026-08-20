// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ProductMarket
/// @notice Простий реєстр продуктів: будь-хто може створити продукт,
///         усі продукти можна прочитати для відображення у фронтенді.
contract ProductMarket {
    struct Product {
        string name;        // назва продукту
        string description; // опис
        uint256 price;       // ціна (у wei)
        address creator;     // адреса акаунта, який створив
        uint256 createdAt;   // часова мітка створення (unix timestamp)
        string imageUrl;     // URL картинки
    }

    Product[] private products;

    event ProductCreated(
        uint256 indexed id,
        address indexed creator,
        string name,
        uint256 price,
        uint256 createdAt,
        string imageUrl
    );

    error EmptyName();
    error ZeroPrice();

    /// @notice Створити новий продукт. Викликається з фронтенду при сабміті форми.
    function createProduct(
        string calldata _name,
        string calldata _description,
        uint256 _price,
        string calldata _imageUrl
    ) external returns (uint256 id) {
        if (bytes(_name).length == 0) revert EmptyName();
        if (_price == 0) revert ZeroPrice();

        products.push(
            Product({
                name: _name,
                description: _description,
                price: _price,
                creator: msg.sender,
                createdAt: block.timestamp,
                imageUrl: _imageUrl
            })
        );

        id = products.length - 1;

        emit ProductCreated(
            id,
            msg.sender,
            _name,
            _price,
            block.timestamp,
            _imageUrl
        );
    }

    /// @notice Кількість продуктів — зручно для фронтенду, щоб пагінувати/ітерувати.
    function productsCount() external view returns (uint256) {
        return products.length;
    }

    /// @notice Отримати один продукт за id.
    function getProduct(uint256 _id) external view returns (Product memory) {
        require(_id < products.length, "invalid id");
        return products[_id];
    }

    /// @notice Отримати всі продукти одним викликом — зручно для рендеру таблиці.
    ///         Для дуже великої кількості продуктів варто замінити на пагінацію
    ///         (getProductsRange), щоб не впертись у ліміти газу/RPC.
    function getAllProducts() external view returns (Product[] memory) {
        return products;
    }

    /// @notice Отримати діапазон продуктів [offset, offset + limit) — для пагінації.
    function getProductsRange(uint256 offset, uint256 limit)
        external
        view
        returns (Product[] memory page)
    {
        uint256 total = products.length;
        if (offset >= total) {
            return new Product[](0);
        }
        uint256 end = offset + limit;
        if (end > total) {
            end = total;
        }
        page = new Product[](end - offset);
        for (uint256 i = offset; i < end; i++) {
            page[i - offset] = products[i];
        }
    }
}
