var inventoryPatch = "nui://@ox_inventory/web/images";
const resourceName = typeof GetParentResourceName === "function" ? GetParentResourceName() : "nv_blackmarket";

window.addEventListener("message", function (data) {
  let item = data.data;
  if (item.action == "market") {
    ShowMarket(item.items);
  }
});

const ShowMarket = function (data) {
  $("div.back-container").fadeIn(300, function () {
    let values = "";
    $("div.main-container").fadeIn(500);
    if (data.length > 0) {
      for (let index = 0; index < data.length; index++) {
        const element = data[index];
        values =
          `
                <div class="itemBox" value="${element.type}">
                    <div class="img-box">
                      <img src="${inventoryPatch}/${element.imageSrc}.png">
                    </div>
                    <div class="item-name">${element.label}</div>
                    ${element.revendication ? `<div class="revendication">Revendication: ${element.revendicationLabel}</div>` : ''}
                    <div class="button-container">
                        <button class="addToCart" data-key="${element.key}" data-name="${element.label}" data-img="${element.imageSrc}" data-price="${element.price}">
                            Ajouter au panier
                        </button>
                        <div class="priceofItem">$${element.price}</div>
                    </div>
                </div>
                ` + values;
      }
      $(".item-body").html(values);
    }
  });
};

$(document).ready(function () {
  $(".action").on("click", function () {
    const target = $(this).data("target");

    if (target === "all") {
      $(".itemBox").show();
    } else {
      $(".itemBox").each(function () {
        const value = $(this).attr("value");
        if (value === target) {
          $(this).show();
        } else {
          $(this).hide();
        }
      });
    }
    $(this).addClass("active").siblings().removeClass("active");
  });
});

function displayCart() {
  var cartArray = shoppingCart.listCart();
  var output = "";
  for (var i = 0; i < cartArray.length; i++) {
    output += `<div class="shopItem">
                <div class="shopItem-left">
                    <div class="shopItem-img">
                        <img src="${inventoryPatch}/${cartArray[i].img}.png">
                    </div>
                    <div class="shopItem-info">
                        <div class="shopItem-name">${cartArray[i].label}</div>
                        <div class="shopItem-price">${cartArray[i].price}$</div>
                    </div>
                </div>
                <div class="shopItem-right">
                    <div class="currentCount act-btn" style="margin-right: 1.5vh;">x1</div>
                    <button class="removeFull act-btn" data-key="${cartArray[i].key}" style="background:rgba(255, 77, 77, 0.2); color:#ff4d4d;">X</button>
                </div>
            </div>`;
  }
  $(".shopcart").html(output);
  $(".total-price").html(shoppingCart.totalCart() + "$");
}

$(document).on("click", ".addToCart", function () {
  var key = $(this).data("key");
  var label = $(this).data("name");
  var price = Number($(this).data("price"));

  if (shoppingCart.getItemByKey(key)) {
    return;
  }

  shoppingCart.addItemToCart(key, label, price, 1, $(this).data("img"));
  displayCart();
});

$(document).on("click", ".removeFull", function (event) {
  var key = $(this).data("key");
  shoppingCart.removeItemFromCartAll(key);
  displayCart();
});

$(document).on("click", ".pay", function () {
  var cartArray = shoppingCart.listCart();
  var paymentMethod = $(this).hasClass("paywithcard") ? "bank" : "cash";
  $.post(
    "https://" + resourceName + "/CompleteOrder",
    JSON.stringify({
      item: cartArray,
      price: shoppingCart.totalCart(),
      method: paymentMethod,
    }),
    function (result) {
      if (result) {
        shoppingCart.clearCart();
        displayCart();
        $(".back-container").hide();
        $(".main-container").hide();
        $.post("https://" + resourceName + "/EscapeFromJs");
      }
    }
  );
});

$(document).ready(function () {
  $(".searchBar-input").on("input", function () {
    const query = $(this).val().toLowerCase();

    $(".itemBox").each(function () {
      const itemName = $(this).find(".item-name").text().toLowerCase();

      if (itemName.includes(query)) {
        $(this).show();
      } else {
        $(this).hide();
      }
    });
  });
});

var shoppingCart = (function () {
  let cart = [];

  function Item(key, label, price, count, img) {
    this.key = key;
    this.label = label;
    this.price = price;
    this.count = count;
    this.img = img;
  }

  function saveCart() {
    sessionStorage.setItem("shoppingCart", JSON.stringify(cart));
  }

  function loadCart() {
    cart = JSON.parse(sessionStorage.getItem("shoppingCart"));
  }
  if (sessionStorage.getItem("shoppingCart") != null) {
    loadCart();
  }
  var obj = {};

  obj.addItemToCart = function (key, label, price, count, img) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        cart[i].count++;
        saveCart();
        return;
      }
    }
    var item = new Item(key, label, price, count, img);
    cart.push(item);
    saveCart();
  };

  obj.getImgByKey = function (key) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        return cart[i].img;
      }
    }
    return false;
  };

  obj.setCountForItem = function (key, count) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        cart[i].count = count;
        break;
      }
    }
    saveCart();
  };

  obj.removeItemFromCart = function (key) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        cart[i].count--;
        if (cart[i].count === 0) {
          cart.splice(i, 1);
        }
        break;
      }
    }
    saveCart();
  };

  obj.getItemByKey = function (key) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        return true;
      }
    }
    return false;
  };

  obj.getCountByKey = function (key) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        return cart[i].count;
      }
    }
    return 0;
  };

  obj.removeItemFromCartAll = function (key) {
    for (var i = 0; i < cart.length; i++) {
      if (cart[i].key === key) {
        cart.splice(i, 1);
        break;
      }
    }
    saveCart();
  };

  obj.clearCart = function () {
    cart = [];
    saveCart();
  };

  obj.totalCount = function () {
    var totalCount = 0;
    for (var i = 0; i < cart.length; i++) {
      totalCount += cart[i].count;
    }
    return totalCount;
  };

  obj.totalCart = function () {
    var totalCart = 0;
    for (var i = 0; i < cart.length; i++) {
      totalCart += cart[i].price * cart[i].count;
    }
    return Number(totalCart.toFixed(2));
  };

  obj.listCart = function () {
    var cartCopy = [];
    for (var i = 0; i < cart.length; i++) {
      var item = cart[i];
      var itemCopy = {
        key: item.key,
        name: item.label,
        label: item.label,
        count: item.count,
        price: item.price,
        img: item.img
      };
      itemCopy.total = Number(item.price * item.count).toFixed(2);
      cartCopy.push(itemCopy);
    }
    return cartCopy;
  };
  return obj;
})();

document.addEventListener("keydown", function (key) {
  if (key.isComposing || key.keyCode === 229) {
    return;
  }
  if (key.keyCode == 27) {
    $(".back-container").hide();
    $(".main-container").hide();
    $.post("https://" + resourceName + "/EscapeFromJs");
  }
});

document.addEventListener("keydown", function (key) {
  if (key.isComposing || key.keyCode === 229) {
    return;
  }
  if (key.keyCode == 27) {
    $(".back-container").hide();
    $(".main-container").hide();
    $.post("https://" + resourceName + "/EscapeFromJs");
  }
});
